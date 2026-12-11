#!/usr/bin/env bash
#
# rofi-common.sh - unified rofi launcher wrapper
#
# Usage examples:
#   rofi-common.sh apps
#   rofi-common.sh windows
#   rofi-common.sh power
#   rofi-common.sh sound-out
#   rofi-common.sh sound-in
#

ROFI_SH="$HOME/.config/rofi/scripts/rofi.sh"

case "${1:-}" in
apps)
  "$ROFI_SH" "rofi -show-icons -show drun -modi run,drun,filebrowser -theme-str 'listview {columns: 2;}'"
  ;;

windows)
  "$ROFI_SH" "rofi -show-icons -show window -modi window -theme-str 'window {width: 600px;} listview {columns: 1;}'"
  ;;

power)
  "$ROFI_SH" "$HOME/.config/rofi/scripts/power-menu.sh"
  ;;

sound-port)
  "$ROFI_SH" "rofi -theme-str 'configuration {show-icons: false;} window { width: 250px;} listview {columns: 1;} element-text {vertical-align: 0.50; horizontal-align: 0.50;} inputbar {enabled: false;}' -modes out:$HOME/.config/rofi/scripts/sound-output-port.sh,in:$HOME/.config/rofi/scripts/sound-input-port.sh -show out"
  ;;

sound)
  "$ROFI_SH" "rofi -theme-str 'configuration {show-icons: false;} window {width: 600px;} listview {columns: 1;} element-text {vertical-align: 0.50; horizontal-align: 0.50;} inputbar {enabled: false;}' -modes outs:$HOME/.config/rofi/scripts/sound-output.sh,ins:$HOME/.config/rofi/scripts/sound-input.sh -show outs"
  ;;

clip)
  "$ROFI_SH" "$HOME/.config/rofi/scripts/cliphist-rofi.sh"
  ;;

web-search)
  "$ROFI_SH" "$HOME/.config/rofi/scripts/web-search.sh"
  ;;

web-bookmarks)
  "$ROFI_SH" "$HOME/.config/rofi/scripts/web-bookmarks.sh"
  ;;

finder)
  "$ROFI_SH" "$HOME/.config/rofi/scripts/finder.sh"
  ;;

gtk-theme)
  "$ROFI_SH" "$HOME/.config/rofi/scripts/theme.sh"
  ;;

nitrosense)
  "$ROFI_SH" "$HOME/.config/rofi/scripts/nitrosense.sh"
  ;;

curd)
  "$ROFI_SH" "$(find "$HOME"/Programs/curd/releases -type f -name "curd" -executable | sort -V | tail -n 1)"
  ;;

ani-cli)
  "$ROFI_SH" "ani-cli --rofi -q 1080"
  ;;

*)
  echo "Usage: $0 {apps|windows|power|sound-out|sound-in|clip|web-search|web-bookmarks|finder|nitrosense|ani-cli}"
  exit 1
  ;;
esac
