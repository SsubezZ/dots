#!/usr/bin/env bash

style_keybinds='window{width: 600px;} listview {columns: 3; lines:6;} mode-switcher {enabled: false;} element-text {vertical-align: 1.50; horizontal-align: 0.50;}'
style_keybinds_theme='window{width: 225px;} inputbar{enabled: false;} listview {columns: 2; lines:1;} mode-switcher {enabled: false;} element-text {vertical-align: 1.50; horizontal-align: 0.50;}'
style_waybar='window {location: north west; x-offset: 90; y-offset: 0; width: 600px;} listview {columns: 3; lines:6;} mode-switcher {enabled: false;} element-text {vertical-align: 1.50; horizontal-align: 0.50;}'
style_waybar_theme='window {location: north west; x-offset: 90; y-offset: 0; width: 225px;} inputbar{enabled: false;} listview {columns: 2; lines:1;} mode-switcher {enabled: false;} element-text {vertical-align: 1.50; horizontal-align: 0.50;}'

if [[ "${1:-}" == "waybar" ]]; then
  style="$style_waybar"
  style_theme="$style_waybar_theme"
else
  style="$style_keybinds"
  style_theme="$style_keybinds_theme"
fi

XSETTINGS_CONF="$HOME/.config/xsettingsd/xsettingsd.conf"

# Make sure config exists
mkdir -p "$(dirname "$XSETTINGS_CONF")"
touch "$XSETTINGS_CONF"

# Directories to search for themes
THEME_DIRS=(
  "$HOME/.themes"
  "$HOME/.local/share/themes"
  "/usr/share/themes"

)

# Collect available themes
themes=()
for dir in "${THEME_DIRS[@]}"; do
  if [ -d "$dir" ]; then
    for t in "$dir"/*; do
      [ -d "$t/gtk-3.0" ] && themes+=("$(basename "$t")")
    done
  fi
done

# Pick GTK theme
theme=$(printf '%s\n' "${themes[@]}" | rofi -i -dmenu -mesg "GTK Theme:" -theme-str "$style")
[ -z "$theme" ] && exit 1

# Auto-detect scheme based on theme name
if [[ "$theme" =~ [Dd]ark ]]; then
  scheme="dark"
  export GTK_DARK="$theme"
elif [[ "$theme" =~ [Ll]ight ]]; then
  scheme="light"
  export GTK_LIGHT="$theme"
else
  # fallback: ask user
  scheme=$(printf '%s\n' "dark" "light" | rofi -i -dmenu -mesg "Color Scheme" -theme-str "$style_theme")
  [ -z "$scheme" ] && exit 1
  if [[ "$scheme" == "dark" ]]; then
    export GTK_DARK="$theme"
  else
    export GTK_LIGHT="$theme"
  fi
fi

"$HOME"/.config/scripts/theme/themechange.sh "$scheme"

# # Apply with gsettings
# if command -v gsettings >/dev/null 2>&1; then
#   gsettings set org.gnome.desktop.interface gtk-theme "$theme"
#   gsettings set org.gnome.desktop.interface color-scheme "$scheme"
# fi
#
# # Apply via xsettingsd (using sed to replace values)
# if grep -q '^Net/ThemeName' "$XSETTINGS_CONF"; then
#   sed -i -e "/^Net\/ThemeName/s/\"[^\"]*\"/\"$theme\"/" "$XSETTINGS_CONF"
# else
#   echo "Net/ThemeName \"$theme\"" >>"$XSETTINGS_CONF"
# fi
#
# # Reload or start xsettingsd
# if pgrep -x xsettingsd >/dev/null; then
#   pkill -HUP xsettingsd
# else
#   nohup xsettingsd >/dev/null 2>&1 &
# fi
#
# $HOME/.config/scripts/theme/gtk.py
#
# notify-send "GTK Theme Applied" "$theme ($scheme)"
