#!/usr/bin/env bash
# Usage: step.sh <volume|brightness> <up|down>
# Rule: below 10 step by 1; from 10 upward step by 2 (even values: 10,12,14...).
# - Next value is computed from the CURRENT real value and snapped to the rule,
#   so it can never drift off-grid.
# - While a step is running, extra key-repeat events are DROPPED (flock -n), so
#   nothing queues up: releasing the key stops the changes immediately.
kind=$1 dir=$2
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/step-$kind.lock"
flock -n 9 || exit 0

next() { # $1 current %, $2 up|down, $3 min, $4 max -> sets $new
  local v=$1
  if [ "$2" = up ]; then
    if [ "$v" -lt 10 ]; then new=$((v + 1)); else new=$(((v / 2 + 1) * 2)); fi
  else
    if [ "$v" -le 10 ]; then new=$((v - 1)); else new=$(((v + 1) / 2 * 2 - 2)); fi
  fi
  [ "$new" -lt "$3" ] && new=$3
  [ "$new" -gt "$4" ] && new=$4
}

case $kind in
  volume)
    read -r _ raw flag < <(wpctl get-volume @DEFAULT_AUDIO_SINK@)
    frac=${raw#*.}; frac=${frac}00; cur=$((10#${raw%%.*} * 100 + 10#${frac:0:2}))
    next "$cur" "$dir" 0 100
    [ -n "$flag" ] && wpctl set-mute @DEFAULT_AUDIO_SINK@ 0
    printf -v out '%d.%02d' $((new / 100)) $((new % 100))
    wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ "$out"
    noctalia msg volume-osd "$new" >/dev/null 2>&1 9>&- & ;;
  brightness)
    IFS=, read -r _ _ raw _ max < <(brightnessctl -m)
    cur=$(((raw * 100 + max / 2) / max))
    next "$cur" "$dir" 1 100
    brightnessctl -q set $(((new * max + 50) / 100))
    noctalia msg brightness-osd "$new" >/dev/null 2>&1 9>&- & ;;
  *) echo "usage: $0 volume|brightness up|down" >&2; exit 1 ;;
esac
