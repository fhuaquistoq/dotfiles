#!/usr/bin/env python3
"""Usage: audio-device.py <output|input> [next|menu|list]

Switch the default speaker or microphone. Works on whatever PipeWire exposes:
HDMI, USB, Bluetooth and, on laptops, each usable port of the internal card.
"""
import json
import os
import subprocess
import sys

ENV = dict(os.environ, LC_ALL="C.UTF-8")


def pactl(*args):
    return subprocess.run(("pactl", *args), env=ENV, check=True, capture_output=True,
                          text=True, timeout=5).stdout


def label(node, port):
    props = node.get("properties", {})
    name = (props.get("device.alias") or props.get("node.nick")
            or props.get("device.description") or node["description"])
    if port is None or port["type"] == "HDMI":
        return name
    if props.get("device.bus") == "pci":
        return port["description"]
    return name


def choices(kind):
    """One entry per (device, port); ports with nothing plugged in are skipped."""
    found = []
    for node in json.loads(pactl("-f", "json", "list", kind + "s")):
        if node.get("properties", {}).get("device.class") == "monitor":
            continue
        ports = node.get("ports") or []
        usable = [p for p in ports if p["availability"] != "not available"]
        if ports and not usable:
            continue
        for port in usable or [None]:
            active = port is None or len(usable) == 1 or port["name"] == node.get("active_port")
            found.append({"node": node["name"], "port": port and port["name"],
                          "active": active, "label": label(node, port)})
    found.sort(key=lambda c: (c["node"], c["port"] or ""))
    seen = {}
    for choice in found:
        text = choice["label"]
        seen[text] = seen.get(text, 0) + 1
        if seen[text] > 1:
            choice["label"] = f"{text} ({seen[text]})"
    return found


def osd(icon, text):
    subprocess.run(("noctalia", "msg", "osd-show", json.dumps({"icon": icon, "value": text})),
                   check=False, stdout=subprocess.DEVNULL)


def main():
    direction = sys.argv[1] if len(sys.argv) > 1 else ""
    action = sys.argv[2] if len(sys.argv) > 2 else "next"
    if direction not in ("output", "input") or action not in ("next", "menu", "list"):
        sys.exit(__doc__)
    kind, icon, title = (("sink", "volume", "Salida de audio") if direction == "output"
                         else ("source", "microphone", "Micrófono"))
    devices = choices(kind)
    default = pactl(f"get-default-{kind}").strip()
    current = next((i for i, d in enumerate(devices) if d["node"] == default and d["active"]), -1)
    if action == "list":
        for i, device in enumerate(devices):
            print("*" if i == current else " ", device["label"])
        return
    if not devices:
        osd(icon, f"{title}: ninguno disponible")
        return
    if action == "menu":
        lines = [("● " if i == current else "○ ") + d["label"] for i, d in enumerate(devices)]
        picked = subprocess.run(("noctalia", "dmenu", "-p", title), input="\n".join(lines),
                                capture_output=True, text=True).stdout.strip("\n")
        if picked not in lines:
            return
        target = devices[lines.index(picked)]
    else:
        target = devices[(current + 1) % len(devices)]
    # WirePlumber remembers the default and moves the streams that follow it.
    if target["port"]:
        pactl(f"set-{kind}-port", target["node"], target["port"])
    pactl(f"set-default-{kind}", target["node"])
    osd(icon, target["label"] + (" (único disponible)" if len(devices) == 1 else ""))


if __name__ == "__main__":
    try:
        main()
    except (OSError, subprocess.SubprocessError) as error:
        sys.exit(f"audio-device: {error}")
