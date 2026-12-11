#!/usr/bin/env bash

current_profile=$(powerprofilesctl list | sed -n 's/^\* \(.*\):$/\1/p')

SET="powerprofilesctl set"

THEME_KEYBIND='configuration {show-icons: false;} window {width: 250px;} inputbar {enabled: false;} element-text {vertical-align: 0.50; horizontal-align: 0.50;} mode-switcher {enabled: false;}'

THEME_WAYBAR='configuration {show-icons: false;} window {location: north east; x-offset: -232; y-offset: 0; width: 250px;} inputbar {enabled: false;} element-text {vertical-align: 0.50; horizontal-align: 0.50;} mode-switcher {enabled: false;}'

if [[ "${1:-}" == "waybar" ]]; then
  THEME="$THEME_WAYBAR"
else
  THEME="$THEME_KEYBIND"
fi

declare -A profile_map=(
  ["power-saver"]="Powersaver"
  ["balanced"]="Balanced"
  ["performance"]="Performance"
)

options=()
active_option=""
for profile in "${!profile_map[@]}"; do
  display_name="${profile_map[$profile]}"
  if [ "$profile" = "$current_profile" ]; then
    active_option="<b><u>$display_name</u></b>"
  else
    options+=("$display_name")
  fi
done

if [ -n "$active_option" ]; then
  options+=("$active_option")
fi

selected_option=$(printf '%s\n' "${options[@]}" | rofi -dmenu -i -markup-rows -mesg "Power Profiles Daemon" -theme-str "$THEME")

selected_option_clean=$(echo "$selected_option" | sed 's/<[^>]*>//g')

case "$selected_option_clean" in
"Powersaver") $SET power-saver ;;
"Balanced") $SET balanced ;;
"Performance") $SET performance ;;
*) echo "Invalid selection." ;;
esac
