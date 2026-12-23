"""Install the greeter without restarting the display manager."""
import os
import pwd
import re
import shutil
import subprocess
import sys
import tempfile
import tomllib
from pathlib import Path

CONFIG = Path("/etc/greetd/config.toml")
ASSETS = CONFIG.parent / "mocha"
WRAPPER = "/usr/bin/noctalia-greeter-session"
MOCHA = f"env NOCTALIA_GREETER_BIN={ASSETS}/launch {WRAPPER}"
DISPLAY_MANAGER = Path("/etc/systemd/system/display-manager.service")
# GNOME Keyring: unlock it with the login password and keep both passwords in step.
KEYRING = {
    Path("/etc/pam.d/greetd"): (
        ("auth", "auth       optional     pam_gnome_keyring.so"),
        ("session", "session    optional     pam_gnome_keyring.so auto_start"),
    ),
    Path("/etc/pam.d/passwd"): (
        ("password", "password   optional     pam_gnome_keyring.so"),
    ),
}


def replace(path, data, mode):
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as tmp:
        name = Path(tmp.name)
        try:
            tmp.write(data)
            tmp.close()
            name.chmod(mode)
            name.replace(path)
        finally:
            name.unlink(missing_ok=True)


def update_config(original, command):
    session = tomllib.loads(original)["default_session"]
    allowed = {("greeter", WRAPPER), ("greeter", MOCHA), ("greeter", "agreety --cmd /bin/sh")}
    if (session.get("user"), session.get("command")) not in allowed:
        raise ValueError(f"Revisa manualmente [default_session] en {CONFIG}.")
    section = re.search(r"(?m)^\[default_session\][^\n]*\n(?:^(?!\s*\[)[^\n]*(?:\n|$))*", original)
    if section is None:
        raise ValueError(f"Falta [default_session] en {CONFIG}.")
    edited, count = re.subn(r"(?m)^(\s*command\s*=).*$", rf'\1 "{command}"', section[0])
    result = original[:section.start()] + edited + original[section.end():]
    expected = dict(session, command=command)
    if count != 1 or tomllib.loads(result)["default_session"] != expected:
        raise ValueError(f"No se pudo validar la nueva configuración de {CONFIG}.")
    return result


def update_pam(original, rules):
    missing = [line for kind, line in rules
               if not re.search(rf"(?m)^[ \t]*-?{kind}[ \t].*\bpam_gnome_keyring\.so\b", original)]
    if not missing:
        return original
    return original.rstrip("\n") + "\n" + "\n".join(missing) + "\n"


def enable_keyring():
    edits = [(path, path.read_text(), rules) for path, rules in KEYRING.items()]
    for path, original, rules in edits:
        result = update_pam(original, rules)
        if result == original:
            continue
        backup = path.with_name(path.name + ".before-dotfiles")
        if not backup.exists():
            shutil.copy2(path, backup)
        replace(path, result.encode(), path.stat().st_mode & 0o777)


def install(mode, wallpaper, username):
    if os.geteuid() != 0:
        raise ValueError("Ejecuta ./dotfiles login como usuario normal.")
    if DISPLAY_MANAGER.is_symlink() and DISPLAY_MANAGER.resolve().name != "greetd.service":
        raise ValueError("Hay otro gestor de inicio habilitado. Sigue la guía de Noctalia para migrarlo.")
    if not os.access(WRAPPER, os.X_OK):
        raise ValueError("Falta noctalia-greeter. Ejecuta ./dotfiles packages.")
    pwd.getpwnam("greeter")
    if not any(Path(root, "pam_gnome_keyring.so").is_file()
               for root in ("/usr/lib/security", "/lib/security")):
        raise ValueError("Falta gnome-keyring. Ejecuta ./dotfiles packages.")
    original = CONFIG.read_text()
    result = update_config(original, MOCHA if mode == "mocha" else WRAPPER)
    subprocess.run(["systemd-tmpfiles", "--create", "noctalia-greeter.conf"], check=True)
    if not (Path("/var/lib/noctalia-greeter/greeter.toml").is_file()):
        subprocess.run(["noctalia-greeter-apply-appearance", "--setup-system"], check=True)
    if mode == "mocha":
        account = pwd.getpwnam(username)
        if account.pw_uid < 1000:
            raise ValueError("Mocha requiere una cuenta de usuario normal.")
        import gi
        gi.require_version("Gdk", "4.0")
        from gi.repository import Gdk

        Gdk.Texture.new_from_filename(str(wallpaper))
        ASSETS.mkdir(mode=0o755, exist_ok=True)
        source = Path(__file__).resolve().parent / "greeter"
        for name, permissions in (("launch", 0o755), ("greeter.py", 0o644), ("style.css", 0o644)):
            replace(ASSETS / name, (source / name).read_bytes(), permissions)
        replace(ASSETS / "wallpaper.png", wallpaper.read_bytes(), 0o644)
        replace(ASSETS / "username", (username + "\n").encode(), 0o644)
    permissions = CONFIG.stat().st_mode & 0o777
    if original != result:
        backup = CONFIG.with_name("config.toml.before-dotfiles")
        if not backup.exists():
            shutil.copy2(CONFIG, backup)
        replace(CONFIG, result.encode(), permissions)
    try:
        subprocess.run(["systemctl", "enable", "greetd.service"], check=True)
    except subprocess.CalledProcessError:
        replace(CONFIG, original.encode(), permissions)
        raise
    enable_keyring()
    print("Login configurado para el próximo arranque.")


if __name__ == "__main__":
    try:
        mode, image, username = sys.argv[1:]
        if mode not in ("stock", "mocha"):
            raise ValueError("Modo de login desconocido.")
        install(mode, Path(image), username)
    except (OSError, ValueError, KeyError, subprocess.CalledProcessError) as error:
        sys.exit(str(error))
