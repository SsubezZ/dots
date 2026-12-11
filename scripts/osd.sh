#!/usr/bin/env bash
set -u

BRIGHTNESS_STEP=5
VOLUME_STEP=5

notify() {
  notify-send \
    -e \
    -a OSD -u low -t 1500 \
    -h string:x-canonical-private-synchronous:OSD \
    -h "int:value:$2" \
    "" \
    "$(printf '<tt>%-25s%3d</tt>' "$1" "$3")"
}

case "${1:-}" in
brightness)
  case "${2:-}" in
  up) brightnessctl set "+${BRIGHTNESS_STEP}%" -q ;;
  down) brightnessctl set "${BRIGHTNESS_STEP}%-" -q ;;
  show) ;;
  *)
    echo "Usage: $0 brightness {up|down|show}" >&2; exit 1
    ;;
  esac

  value=$(brightnessctl -m | cut -d, -f4 | tr -d %)
  notify "Brightness" "${value:-0}" "${value:-0}"
  ;;

volume)
  case "${2:-}" in
  sink) target=@DEFAULT_AUDIO_SINK@ name=Volume limit=2.0 max=200 ;;
  source) target=@DEFAULT_AUDIO_SOURCE@ name=Microphone limit=1.0 max=100 ;;
  *)
    echo "Usage: $0 volume {sink|source} {up|down|mute|show}" >&2; exit 1
    ;;
  esac

  case "${3:-}" in
  up) wpctl set-volume -l "$limit" "$target" "${VOLUME_STEP}%+" ;;
  down) wpctl set-volume -l "$limit" "$target" "${VOLUME_STEP}%-" ;;
  mute) wpctl set-mute "$target" toggle ;;
  show) ;;
  *)
    echo "Usage: $0 volume {sink|source} {up|down|mute|show}" >&2; exit 1
    ;;
  esac

  status=$(wpctl get-volume "$target")
  value=$(printf '%s\n' "$status" | awk '{ printf "%d", ($2 * 100) + 0.5 }')
  bar=$((value * 100 / max))
  ((bar > 100)) && bar=100
  ((bar < 0)) && bar=0

  text=$name
  [[ $status == *"[MUTED]"* ]] && text="$name: Muted"
  notify "$text" "$bar" "$value"
  ;;

*)
  echo "Usage: $0 {brightness|volume} ..." >&2
  exit 1
  ;;
esac
