#!/usr/bin/env bash
# Usage: monitor-mode.sh [toggle|mirror|extend]
f="$HOME/.local/state/hypr/monitor-mode"
mkdir -p "$(dirname "$f")"
cur=$(cat "$f" 2>/dev/null || echo mirror)
case "${1:-toggle}" in
  mirror|extend) new=$1 ;;
  *) [ "$cur" = mirror ] && new=extend || new=mirror ;;
esac
echo "$new" > "$f"
hyprctl reload >/dev/null
notify-send -a Monitors "Modo de pantalla" "$new" 2>/dev/null || true
