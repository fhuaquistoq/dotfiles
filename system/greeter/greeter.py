#!/usr/bin/python3
"""GTK front end for greetd. Credential verification stays in greetd/PAM."""

import argparse
import json
import os
import pwd
import shlex
import shutil
import socket
import struct
import sys
import threading
from pathlib import Path

import gi

gi.require_versions({"Gdk": "4.0", "Graphene": "1.0", "Gsk": "4.0", "Gtk": "4.0"})
from gi.repository import Gdk, Gio, GLib, Graphene, Gsk, Gtk

ASSETS = Path(__file__).resolve().parent


def sessions():
    entries = []
    for path in Path("/usr/share/wayland-sessions").glob("*.desktop"):
        entry = Gio.DesktopAppInfo.new_from_filename(str(path))
        if entry is None or entry.get_is_hidden():
            continue
        command = shlex.split(entry.get_commandline() or "")
        if command and shutil.which(command[0]) and not any("%" in arg for arg in command):
            entries.append((path.stem, entry.get_name(), command))
    return sorted(entries, key=lambda entry: (entry[0] != "hyprland-uwsm", entry[1]))


class Greetd:
    def __init__(self, path):
        self.path = path
        self.socket = None
        self.reader = None

    def request(self, kind, **fields):
        if self.socket is None:
            with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as connection:
                connection.settimeout(120)
                connection.connect(self.path)
                self.socket = connection.dup()
            self.reader = self.socket.makefile("rb")
        payload = json.dumps({"type": kind, **fields}).encode()
        self.socket.sendall(struct.pack("=I", len(payload)) + payload)
        header = self.reader.read(4)
        if len(header) != 4:
            raise OSError("greetd closed the connection")
        size, = struct.unpack("=I", header)
        if size > 1024 * 1024:
            raise OSError("Unexpected greetd response size")
        return json.loads(self.reader.read(size))

    def close(self):
        if self.reader is not None:
            self.reader.close()
            self.reader = None
        if self.socket is not None:
            self.socket.close()
            self.socket = None


def rectangle(x, y, width, height):
    return Graphene.Rect().init(x, y, width, height)


class Artwork(Gtk.Widget):
    def __init__(self, texture, portrait=False, wallpaper_portrait=False):
        super().__init__()
        self.texture = texture
        self.portrait = portrait
        self.wallpaper_portrait = wallpaper_portrait
        self.dimmed = False
        self.set_can_target(False)
        if portrait:
            self.set_size_request(100, 100)

    def do_snapshot(self, snapshot):
        width, height = self.get_width(), self.get_height()
        bounds = rectangle(0, 0, width, height)
        if self.portrait:
            circle = Gsk.RoundedRect()
            circle.init_from_rect(bounds, width / 2)
            snapshot.push_rounded_clip(circle)
        else:
            snapshot.push_clip(bounds)
        if self.dimmed:
            snapshot.push_blur(32)

        image_width, image_height = self.texture.get_width(), self.texture.get_height()
        scale = max(width / image_width, height / image_height)
        if self.wallpaper_portrait:
            scale *= 1.85
        image_width, image_height = image_width * scale, image_height * scale
        center_y = 0.42 if self.wallpaper_portrait else 0.5
        snapshot.append_texture(self.texture, rectangle(
            (width - image_width) / 2, height / 2 - image_height * center_y,
            image_width, image_height,
        ))
        if self.dimmed:
            snapshot.pop()
            tint = Gdk.RGBA()
            tint.parse("rgba(17, 17, 27, 0.76)")
            snapshot.append_color(tint, bounds)
        snapshot.pop()


class Login(Gtk.ApplicationWindow):
    def __init__(self, app, options):
        super().__init__(application=app, title="Inicio de sesión")
        self.options = options
        self.account = pwd.getpwnam(options.user)
        self.session_entries = sessions()
        self.client = None if options.preview else Greetd(os.environ["GREETD_SOCK"])
        self.revealed = False
        self.authenticated = False
        self.response_needed = False
        self.busy = False
        self.size = (0, 0)

        self.set_decorated(False)
        self.set_default_size(1100, 690)
        if not options.windowed:
            self.fullscreen()
            self.connect("realize", lambda _: self.get_surface().connect("layout", self.hold_size))

        wallpaper = Gdk.Texture.new_from_filename(str(options.wallpaper))
        avatar_path = ASSETS / "avatar.png"
        has_avatar = avatar_path.is_file()
        avatar = Gdk.Texture.new_from_filename(str(avatar_path)) if has_avatar else wallpaper

        overlay = Gtk.Overlay()
        self.set_child(overlay)
        self.background = Artwork(wallpaper)
        overlay.set_child(self.background)

        self.form = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=14,
                            halign=Gtk.Align.CENTER, valign=Gtk.Align.CENTER)
        self.form.add_css_class("login-card")
        overlay.add_overlay(self.form)

        ring = Gtk.Box(halign=Gtk.Align.CENTER)
        ring.add_css_class("avatar")
        ring.append(Artwork(avatar, portrait=True, wallpaper_portrait=not has_avatar))
        self.form.append(ring)

        real_name = self.account.pw_gecos.split(",", 1)[0] or self.account.pw_name
        name = Gtk.Label(label=real_name)
        name.add_css_class("account")
        name.set_margin_bottom(6)
        self.form.append(name)

        row = Gtk.Box(spacing=8)
        self.form.append(row)
        self.entry = Gtk.Entry(placeholder_text="Contraseña", visibility=False, hexpand=True,
                               input_purpose=Gtk.InputPurpose.PASSWORD, width_chars=22)
        self.entry.connect("activate", self.submit)
        row.append(self.entry)
        self.enter = Gtk.Button(icon_name="go-next-symbolic")
        self.enter.update_property([Gtk.AccessibleProperty.LABEL], ["Iniciar sesión"])
        self.enter.add_css_class("submit")
        self.enter.connect("clicked", self.submit)
        row.append(self.enter)
        self.status = Gtk.Label(wrap=True, max_width_chars=33, justify=Gtk.Justification.CENTER)
        self.status.add_css_class("status")
        self.status.set_visible(False)
        self.form.append(self.status)

        self.build_session_picker(overlay)

        self.form.set_visible(False)
        self.session.set_visible(False)

        # Popups freeze the greeter compositor: it never configures them. That
        # rules out drop-downs, tooltips and the entry's context menu.
        press = Gtk.GestureClick(button=0, propagation_phase=Gtk.PropagationPhase.CAPTURE)
        press.connect("pressed", self.pointer_pressed)
        overlay.add_controller(press)
        keys = Gtk.EventControllerKey(propagation_phase=Gtk.PropagationPhase.CAPTURE)
        keys.connect("key-pressed", self.key_pressed)
        self.add_controller(keys)

    def hold_size(self, _surface, width, height):
        # The greeter compositor reports neither the fullscreen state nor the
        # logical output size, so with fractional scaling GTK would shrink the
        # window on its next relayout. Keep the size the compositor gave us.
        size = max(width, self.size[0]), max(height, self.size[1])
        if size != self.size:
            self.size = size
            self.background.set_size_request(*size)

    def build_session_picker(self, overlay):
        labels = [name for _, name, _ in self.session_entries]
        self.selected = 0
        self.session = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8,
                               halign=Gtk.Align.CENTER, valign=Gtk.Align.END)
        self.session.add_css_class("session")
        self.session.set_sensitive(bool(labels))
        self.session.set_margin_bottom(28)
        overlay.add_overlay(self.session)

        self.choices = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2, visible=False)
        self.choices.add_css_class("choices")
        self.session.append(self.choices)
        for index, label in enumerate(labels):
            choice = Gtk.Button(label=label)
            choice.connect("clicked", self.select_session, index)
            self.choices.append(choice)

        toggle = Gtk.Button(halign=Gtk.Align.CENTER)
        toggle.add_css_class("current")
        toggle.update_property([Gtk.AccessibleProperty.LABEL], ["Gestor de ventanas"])
        toggle.connect("clicked", lambda _: self.choices.set_visible(not self.choices.get_visible()))
        self.session.append(toggle)
        content = Gtk.Box(spacing=8)
        toggle.set_child(content)
        self.current = Gtk.Label(label=labels[0] if labels else "Sin sesiones disponibles")
        content.append(self.current)
        content.append(Gtk.Image(icon_name="pan-down-symbolic"))

    def select_session(self, _button, index):
        self.selected = index
        self.current.set_text(self.session_entries[index][1])
        self.choices.set_visible(False)
        self.entry.grab_focus()

    def pointer_pressed(self, gesture, *_args):
        if gesture.get_current_button() == Gdk.BUTTON_SECONDARY:
            gesture.set_state(Gtk.EventSequenceState.CLAIMED)
        if not self.revealed:
            gesture.set_state(Gtk.EventSequenceState.CLAIMED)
            self.reveal()

    def key_pressed(self, _controller, key, _code, state):
        if not self.revealed:
            self.reveal()
            return True
        shift = state & Gdk.ModifierType.SHIFT_MASK
        if key == Gdk.KEY_Menu or (key == Gdk.KEY_F10 and shift):
            return True
        # Focus sits on the text widget inside the entry, never on the entry itself.
        focus = self.get_focus()
        typing = focus is not None and focus.is_ancestor(self.entry)
        if key == Gdk.KEY_Escape and typing and not self.busy:
            self.entry.set_text("")
            self.message("")
            self.choices.set_visible(False)
            self.revealed = False
            self.form.set_visible(False)
            self.session.set_visible(False)
            self.background.dimmed = False
            self.background.queue_draw()
            return True
        return False

    def reveal(self):
        self.revealed = True
        self.background.dimmed = True
        self.background.queue_draw()
        self.form.set_visible(True)
        self.session.set_visible(True)
        self.entry.grab_focus()

    def message(self, text):
        self.status.set_text(text)
        self.status.set_visible(bool(text))

    def submit(self, _widget):
        if self.busy or not self.session_entries:
            return
        if self.client is None:
            self.entry.set_text("")
            self.message("Vista de prueba")
            return
        if self.authenticated:
            self.dispatch("start_session")
        elif self.response_needed:
            self.dispatch("post_auth_message_response", response=self.entry.get_text())
        else:
            self.dispatch("create_session", username=self.account.pw_name,
                          first_response=self.entry.get_text())
        self.entry.set_text("")

    def dispatch(self, kind, first_response=None, **fields):
        self.busy = True
        self.form.set_sensitive(False)
        self.session.set_sensitive(False)
        if kind == "start_session":
            _, _, command = self.session_entries[self.selected]
            fields = {"cmd": command, "env": []}

        def run(first_response):
            notices = []
            try:
                reply = self.client.request(kind, **fields)
                while reply["type"] == "auth_message":
                    prompt = reply["auth_message_type"]
                    if prompt in ("info", "error"):
                        notices.append(reply["auth_message"])
                        reply = self.client.request("post_auth_message_response", response=None)
                    elif prompt == "secret" and first_response is not None and first_response:
                        reply = self.client.request("post_auth_message_response", response=first_response)
                        first_response = None
                    else:
                        break
                if reply["type"] == "error":
                    self.client.request("cancel_session")
                    self.client.close()
                GLib.idle_add(self.handle_reply, kind, reply, "\n".join(notices))
            except (OSError, ValueError, KeyError):
                self.client.close()
                GLib.idle_add(self.handle_reply, kind, {"type": "unavailable"}, "")

        threading.Thread(target=run, args=(first_response,), daemon=True).start()

    def handle_reply(self, kind, reply, notices):
        self.busy = False
        self.form.set_sensitive(True)
        self.session.set_sensitive(bool(self.session_entries))
        self.authenticated = reply["type"] == "success"
        self.response_needed = reply["type"] == "auth_message"
        if self.authenticated:
            if kind == "start_session":
                self.client.close()
                self.get_application().quit()
            else:
                self.dispatch("start_session")
            return
        if self.response_needed:
            secret = reply["auth_message_type"] == "secret"
            self.entry.set_visibility(not secret)
            self.entry.set_input_purpose(Gtk.InputPurpose.PASSWORD if secret else Gtk.InputPurpose.FREE_FORM)
            prompt = reply["auth_message"].strip().rstrip(":")
            self.entry.set_placeholder_text("Contraseña" if prompt.lower() == "password" else prompt)
            self.message(notices)
        else:
            self.entry.set_visibility(False)
            self.entry.set_input_purpose(Gtk.InputPurpose.PASSWORD)
            self.entry.set_placeholder_text("Contraseña")
            if reply.get("error_type") == "auth_error":
                self.message("No se pudo iniciar sesión. Revisa tu contraseña.")
            else:
                self.message("No se pudo iniciar la sesión. Inténtalo de nuevo.")
        self.entry.grab_focus()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--user", required=True)
    parser.add_argument("--wallpaper", type=Path, default=ASSETS / "wallpaper.png")
    parser.add_argument("--preview", action="store_true")
    parser.add_argument("--windowed", action="store_true")
    options = parser.parse_args()
    startup_failed = False

    def activate(app):
        nonlocal startup_failed
        if app.get_active_window() is not None:
            app.get_active_window().present()
            return
        try:
            Gtk.Settings.get_default().set_property("gtk-application-prefer-dark-theme", True)
            css = Gtk.CssProvider()
            css.load_from_path(str(ASSETS / "style.css"))
            Gtk.StyleContext.add_provider_for_display(
                Gdk.Display.get_default(), css, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
            )
            Login(app, options).present()
        except Exception as error:
            print(f"mocha-greeter: {error}", file=sys.stderr)
            startup_failed = True
            app.quit()

    app = Gtk.Application(flags=Gio.ApplicationFlags.NON_UNIQUE)
    app.connect("activate", activate)
    result = app.run([])
    raise SystemExit(1 if startup_failed else result)


if __name__ == "__main__":
    main()
