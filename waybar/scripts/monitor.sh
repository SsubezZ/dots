#!/usr/bin/env bash
set -euo pipefail

MONITOR="HDMI-A-1"
INTERNAL="eDP-1"

notify() {
  local msg="$1"
  sleep 1
  notify-send --app-name="Monitor" -i video-display-symbolic "$msg" -e -h string:x-canonical-private-synchronous:monitor

}

disable_monitor() {
  hyprctl keyword monitor "$MONITOR, disable"
  notify "$MONITOR disabled"
}

mirror_monitor() {
  hyprctl keyword monitor "$MONITOR, preferred, auto, 1.0, mirror,$INTERNAL"
  notify "$MONITOR mirroring $INTERNAL"
}

enable_monitor() {
  hyprctl keyword monitor "$MONITOR, preferred, auto-left, 1.0"
  notify "$MONITOR enabled"
}

# Get status for Waybar
get_status() {
  if ! hyprctl monitors | grep -q "$MONITOR"; then
    ICON="󰶐" # monitor disabled
    TOOLTIP="HDMI-A-1 Disabled"
    STATE="disabled"
  else
    # Check if mirrored with eDP-1
    MIRROR=$(hyprctl monitors | grep "$MONITOR" | grep -q "mirror:$INTERNAL" && echo true || echo false)
    if [ "$MIRROR" = true ]; then
      ICON="󰍺"
      TOOLTIP="HDMI-A-1 Mirrored"
      STATE="mirrored"
    else
      ICON="󰍹"
      TOOLTIP="HDMI-A-1 Normal"
      STATE="enabled"
    fi
  fi

  printf '{"text":"%s","tooltip":"%s","class":"%s"}\n' "$ICON" "$TOOLTIP" "$STATE"
}

case "${1-}" in
toggle)
  if hyprctl monitors | grep -q "$MONITOR"; then
    disable_monitor
  else
    enable_monitor
  fi
  ;;
mirror)
  mirror_monitor
  ;;
reset | normal) enable_monitor ;;
esac

get_status
