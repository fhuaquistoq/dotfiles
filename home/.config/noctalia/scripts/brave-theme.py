#!/usr/bin/env python3
"""Build the Brave/Chromium theme extension from the noctalia palette."""
import json, os
base = os.path.expanduser("~/.config/noctalia/generated")
c = json.load(open(f"{base}/brave-colors.json"))
rgb = lambda h: [int(h[i:i + 2], 16) for i in (1, 3, 5)]
out = f"{base}/brave-theme"
os.makedirs(out, exist_ok=True)
manifest = {
    "manifest_version": 3,
    "name": "Noctalia Palette",
    "version": "1.%d.%d" % divmod(int(os.path.getmtime(f"{base}/brave-colors.json")) % (65535 * 65535), 65535),
    "theme": {
        "colors": {
            "frame": rgb(c["frame"]), "frame_inactive": rgb(c["frame"]),
            "toolbar": rgb(c["toolbar"]), "tab_text": rgb(c["text"]),
            "tab_background_text": rgb(c["text_dim"]), "bookmark_text": rgb(c["text"]),
            "ntp_background": rgb(c["frame"]), "ntp_text": rgb(c["text"]),
            "ntp_link": rgb(c["accent"]), "button_background": rgb(c["toolbar"]),
            "omnibox_background": rgb(c["field"]), "omnibox_text": rgb(c["text"]),
        },
        "properties": {"ntp_background_alignment": "center"},
    },
}
json.dump(manifest, open(f"{out}/manifest.json", "w"), indent=2)
