#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Usage: $0 <border-radius-value>"
  exit 1
fi

R=$1
if ! [[ "$R" =~ ^[0-9]+$ ]]; then
  echo "Error: Border radius must be a numeric value."
  exit 1
fi

CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"

clamp() {
  local v=$(($1))
  ((v < 0)) && v=0
  echo "$v"
}

# Derived radii
GRADIENT=$(clamp "R - 6")
MAKO_SMALL=$(clamp "R - 2")
MAKO_PROGRESS=$(clamp "R - 6")
ROUNDFRAME_RADIUS=$((R + 4))
UMBRIEL_BUTTON=$(clamp "R - 7")
UMBRIEL_INPUT=$(clamp "R - 6")

# ---------------------------------------------------------------------------
# Editing helpers
# ---------------------------------------------------------------------------

# key=value / key = value  (lua, conf, ini, toml-free files)
set_kv() {
  local file="$1" key="$2" value="$3"
  [ -f "$file" ] || {
    echo "skip (missing): $file"; return 0
  }
  sed -i -E "s/^([[:space:]]*${key}[[:space:]]*=[[:space:]]*)[0-9]+/\1${value}/" "$file"
}

# property: 10px;  (css / rasi)
set_css() {
  local file="$1" prop="$2" value="$3"
  [ -f "$file" ] || {
    echo "skip (missing): $file"; return 0
  }
  sed -i -E "s/^([[:space:]]*${prop}:[[:space:]]*)[0-9]+px/\1${value}px/" "$file"
}

# key = 10 inside a specific TOML section only
set_toml() {
  local file="$1" section="$2" key="$3" value="$4"
  [ -f "$file" ] || {
    echo "skip (missing): $file"; return 0
  }
  SECTION="$section" KEY="$key" VALUE="$value" perl -pi -e '
		if (/^\s*\[([^\]]+)\]/) { $sec = $1 }
		if (defined $sec && $sec eq $ENV{SECTION} && /^(\s*\Q$ENV{KEY}\E\s*=\s*)\d+/) {
			$_ = $1 . $ENV{VALUE} . "\n";
		}
	' "$file"
}

# ---------------------------------------------------------------------------
# Apply radius
# ---------------------------------------------------------------------------

# Compositors / WM
set_kv "$CONFIG/hypr/hyprland.lua" rounding "$R"
set_kv "$CONFIG/hypr/hyprland.lua" gradient_rounding "$GRADIENT"
set_kv "$CONFIG/hypr/hyprlock.conf" rounding "$R"

# Umbriel (only corner radii, never the blur radius)
for f in "$CONFIG/umbriel/config.toml" "$CONFIG/umbriel/configd.toml"; do
  set_toml "$f" appearance corner_radius "$R"
  set_toml "$f" appearance.title_bar button_corner_radius "$UMBRIEL_BUTTON"
  set_toml "$f" appearance.tab_bar corner_radius "$UMBRIEL_INPUT"
done

# Bars / panels
for f in "$CONFIG"/waybar/style*.css; do
  set_css "$f" border-radius "$R"
done
set_css "$CONFIG/swaync/style.css" border-radius "$R"
set_css "$CONFIG/swayosd/style.css" border-radius "$R"

# Notifications
set_kv "$CONFIG/mako/config" border-radius "$R"
set_kv "$CONFIG/mako/config" center-border-radius "$MAKO_SMALL"
set_kv "$CONFIG/mako/config" icon-radius "$MAKO_SMALL"
set_kv "$CONFIG/mako/config" center-dismiss-button-radius "$MAKO_SMALL"
set_kv "$CONFIG/mako/config" action-button-radius "$MAKO_SMALL"
set_kv "$CONFIG/mako/config" progress-radius "$MAKO_PROGRESS"

# Rofi: global radius only (window/theme-specific 0s are intentional)
set_css "$CONFIG/rofi/config.rasi" border-radius "$R"
if [ -f "$CONFIG/rofi/theme.rasi" ]; then
  RADIUS="$R" perl -0pi -e 's/(\*\s*\{[^}]*?border-radius:\s*)\d+px/${1} . $ENV{RADIUS} . "px"/se' "$CONFIG/rofi/theme.rasi"
fi

# Media / frame
set_kv "$CONFIG/mpv/script-opts/uosc.conf" border_radius "$R"
set_kv "$CONFIG/roundframe/config.ini" radius "$ROUNDFRAME_RADIUS"

# ---------------------------------------------------------------------------
# Reload only what is actually running
# ---------------------------------------------------------------------------

has() { pgrep -x "$1" >/dev/null 2>&1; }
reload_if() {
  local proc="$1"; shift
  if has "$proc"; then "$@" || true; fi
}

# reload_if Hyprland hyprctl reload config-only
# reload_if waybar      pkill -USR2 -x waybar
reload_if swaync swaync-client -rs
reload_if mako makoctl reload
reload_if roundframe pkill -USR1 -x roundframe
# reload_if umbriel umbriel msg config-reload

echo "Updated border radius to $R."
