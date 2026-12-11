#!/usr/bin/env python3
from pathlib import Path
import gi
import json
import shutil
import subprocess

gi.require_version("Gtk", "3.0")
from gi.repository import Gtk


# ---------- Helpers ----------
def rgba_to_hex(color):
    """Convert RGBA to hex color."""
    return "#{:02X}{:02X}{:02X}".format(
        int(color.red * 255), int(color.green * 255), int(color.blue * 255)
    )


def hex_to_rgb(hex_color):
    """Convert hex color to RGB tuple."""
    hex_color = hex_color.lstrip("#")
    return tuple(int(hex_color[i : i + 2], 16) for i in (0, 2, 4))


def brightness(r, g, b):
    """Calculate perceived brightness of RGB color."""
    return 0.299 * r + 0.587 * g + 0.114 * b


def auto_adjust(hex_color, step=20):
    """Adjust color brightness; lighten dark colors and darken light colors."""
    r, g, b = hex_to_rgb(hex_color)
    br = brightness(r, g, b)
    if br < 128:  # dark → lighten
        r, g, b = r + step, g + step, b + step
    else:  # light → darken
        r, g, b = r - step, g - step, b - step
    r, g, b = max(0, min(255, r)), max(0, min(255, g)), max(0, min(255, b))
    return "#{:02X}{:02X}{:02X}".format(r, g, b)


def clamp_border(hex_color):
    """Avoid pure white (#FFFFFF) or pure black (#000000) for borders."""
    r, g, b = hex_to_rgb(hex_color)
    if (r, g, b) == (0, 0, 0):
        return "#202020"
    if (r, g, b) == (255, 255, 255):
        return "#E0E0E0"
    return hex_color


def muted_foreground(fg):
    """Generate readable muted foreground with mid-range contrast."""
    r, g, b = hex_to_rgb(fg)
    br = brightness(r, g, b)
    if br > 180:  # too bright
        r, g, b = [int(x * 0.6) for x in (r, g, b)]
    elif br < 75:  # too dark
        r, g, b = [int(x + (255 - x) * 0.4) for x in (r, g, b)]
    return "#{:02X}{:02X}{:02X}".format(r, g, b)


def safe_accent(accent, bg):
    """Ensure accent color contrasts with background."""
    r1, g1, b1 = hex_to_rgb(accent)
    r2, g2, b2 = hex_to_rgb(bg)
    contrast = abs(brightness(r1, g1, b1) - brightness(r2, g2, b2))
    if contrast < 50:  # too close
        return auto_adjust(accent, step=40)
    return accent


def rgba_string(hex_color, alpha=0.75):
    """Convert hex color to RGBA string with specified alpha."""
    r, g, b = hex_to_rgb(hex_color)
    return f"rgba({r}, {g}, {b}, {alpha})"


def hex_to_rgb_str(hex_color):
    """Convert hex color to rgb(HEX) format."""
    hex_color = hex_color.lstrip("#")
    return f"rgb({hex_color})"


def hex_to_rgba_str(hex_color, alpha="CC"):
    """Convert hex color to rgba(HEX) format with hex alpha."""
    hex_color = hex_color.lstrip("#")
    return f"rgba({hex_color}{alpha})"


def hex_to_rgba8(hex_color, alpha="FF"):
    """Convert hex color to #RRGGBBAA format."""
    hex_color = hex_color.lstrip("#")
    return f"#{hex_color.upper()}{alpha.upper()}"


# ---------- GTK Named Colors ----------
Gtk.init([])

settings = Gtk.Settings.get_default()

window = Gtk.Window()
window.realize()

style_context = window.get_style_context()

colors = {}

named_colors = [
    "theme_fg_color",
    "theme_bg_color",
    "theme_text_color",
    "theme_selected_bg_color",
    "borders",
]

for name in named_colors:
    ok, rgba = style_context.lookup_color(name)
    if ok:
        colors[name] = rgba_to_hex(rgba)

window.destroy()

# ---------- Detect dark/light theme ----------
gtk_theme = settings.get_property("gtk-theme-name")
gtk_dark = settings.get_property("gtk-application-prefer-dark-theme")

bg_color = colors.get("theme_bg_color", "#000000")

r, g, b = hex_to_rgb(bg_color)
is_dark_theme = brightness(r, g, b) < 128

print(f"GTK theme: {gtk_theme}")
print(f"GTK prefers dark: {gtk_dark}")
print(f"Detected background: {bg_color}")
print(f"Detected mode: {'dark' if is_dark_theme else 'light'}")

# ---------- Core palette ----------
palette = {
    "background:": bg_color,
    "background-alt:": auto_adjust(bg_color, step=(-5 if is_dark_theme else 15)),
    "foreground:": colors.get(
        "theme_fg_color", "#FFFFFF" if is_dark_theme else "#000000"
    ),
    "selected:": colors.get("theme_selected_bg_color", "#3399FF"),
    "active:": bg_color,
    "urgent:": auto_adjust(
        colors.get("theme_selected_bg_color", "#3399FF"),
        step=(-17 if is_dark_theme else -10),
    ),
    "border:": clamp_border(auto_adjust(bg_color, step=(28 if is_dark_theme else 15))),
    "background-alpha:": rgba_string(bg_color, alpha=0.9),
}

system_colors = {
    "accent": safe_accent(palette["selected:"], bg_color),
    "muted": muted_foreground(palette["foreground:"]),
    "border": palette["border:"],
}

# ---------- Write Hyprland ----------
hypr_dir = Path.home() / ".config" / "hypr" / "themes"
hypr_mode = "dark" if is_dark_theme else "light"
hypr_lua_file = hypr_dir / f"theme-{hypr_mode}.lua"

hypr_colors = {
    "background": hex_to_rgb_str(palette["background:"]),
    "foreground": hex_to_rgb_str(palette["foreground:"]),
    "accent": hex_to_rgb_str(system_colors["accent"]),
    "border": hex_to_rgba_str(system_colors["border"], "66"),
    "muted": hex_to_rgba_str(system_colors["muted"], "FF"),
}

# --- Hyprland Lua config (hyprland.lua requires themes/theme.lua) ---
lua_template = f"""-- {'Dark' if is_dark_theme else 'Light'} theme colors and decoration values for Hyprland (Lua config).
local colors = {{
  background = "{hypr_colors['background']}",
  foreground = "{hypr_colors['foreground']}",
  accent     = "{hypr_colors['accent']}",
  border     = "{hypr_colors['border']}",
  muted      = "{hypr_colors['muted']}",
}}

return colors
"""

if hypr_lua_file.exists():
    with open(hypr_lua_file, "r", encoding="utf-8") as f:
        lua_lines = f.readlines()

    new_lua_lines = []
    in_colors = False
    colors_updated = set()
    for line in lua_lines:
        stripped = line.strip()
        if stripped.startswith("local colors"):
            in_colors = True
            new_lua_lines.append(line)
            continue
        if in_colors and stripped.startswith("}"):
            for key, value in hypr_colors.items():
                if key not in colors_updated:
                    new_lua_lines.append(f'  {key:<10} = "{value}",\n')
            in_colors = False
            new_lua_lines.append(line)
            continue
        if in_colors and "=" in stripped:
            key = stripped.split("=", 1)[0].strip()
            if key in hypr_colors:
                new_lua_lines.append(f'  {key:<10} = "{hypr_colors[key]}",\n')
                colors_updated.add(key)
                continue
        new_lua_lines.append(line)

    hypr_lua_file.write_text("".join(new_lua_lines), encoding="utf-8")
else:
    hypr_lua_file.parent.mkdir(parents=True, exist_ok=True)
    hypr_lua_file.write_text(lua_template, encoding="utf-8")

# --- Hyprlang colors for hyprlock (hyprlock is Hyprlang-only) ---
hypr_r, hypr_g, hypr_b = hex_to_rgb(palette["background:"])
hypr_shadow_factor = 0.75 if is_dark_theme else 0.6
hypr_shadow = "#{:02X}{:02X}{:02X}".format(
    int(hypr_r * hypr_shadow_factor),
    int(hypr_g * hypr_shadow_factor),
    int(hypr_b * hypr_shadow_factor),
)
hyprlock_colors = {**hypr_colors, "shadow": hex_to_rgb_str(hypr_shadow)}

hyprlock_colors_file = hypr_dir / "hyprlock_colors.conf"
hyprlock_colors_lines = [
    f"${key:<14} = {value}" for key, value in hyprlock_colors.items()
]
hypr_dir.mkdir(parents=True, exist_ok=True)
hyprlock_colors_file.write_text(
    "\n".join(hyprlock_colors_lines) + "\n", encoding="utf-8"
)

# ---------- Write Rofi ----------
icon_theme = settings.get_property("gtk-icon-theme-name")
rofi_file = (
    Path.home() / f".config/rofi/theme-{'dark' if is_dark_theme else 'light'}.rasi"
)
rofi_block = ["* {"]
for k, v in palette.items():
    rofi_block.append(f"  {k:<28} {v};")
rofi_block.append("}")
rofi_block.append("")
rofi_block.append("configuration {")
rofi_block.append(f'  icon-theme:{"":18}"{icon_theme}";')
rofi_block.append("}")
rofi_file.parent.mkdir(parents=True, exist_ok=True)
with open(rofi_file, "w", encoding="utf-8") as f:
    f.write("\n".join(rofi_block))

# ---------- Write Alacritty ----------
alacritty_mode = "dark" if is_dark_theme else "light"
alacritty_file = Path.home() / f".config/alacritty/theme-{alacritty_mode}.toml"
alacritty_selector_file = Path.home() / ".config/alacritty/theme.toml"
lines = []
if alacritty_file.exists():
    with open(alacritty_file, "r", encoding="utf-8") as f:
        lines = f.readlines()

new_lines = []
bg_done = fg_done = False
for line in lines:
    stripped = line.strip()
    key = stripped.split("=", 1)[0].strip() if "=" in stripped and not stripped.startswith("#") else ""
    if key == "background" and not bg_done:
        new_lines.append(
            f'background = "0x{palette["background:"].lstrip("#").lower()}"\n'
        )
        bg_done = True
    elif key == "foreground" and not fg_done:
        new_lines.append(
            f'foreground = "0x{palette["foreground:"].lstrip("#").lower()}"\n'
        )
        fg_done = True
    else:
        new_lines.append(line)

missing_lines = []
if not bg_done:
    missing_lines.append(
        f'background = "0x{palette["background:"].lstrip("#").lower()}"\n'
    )
if not fg_done:
    missing_lines.append(
        f'foreground = "0x{palette["foreground:"].lstrip("#").lower()}"\n'
    )
if missing_lines:
    insert_at = None
    for i, line in enumerate(new_lines):
        if line.strip() == "[colors.primary]":
            insert_at = i + 1
            break
    if insert_at is not None:
        new_lines[insert_at:insert_at] = missing_lines
    else:
        if new_lines and not new_lines[-1].endswith("\n"):
            new_lines[-1] += "\n"
        if new_lines:
            new_lines.append("\n")
        new_lines.append("[colors.primary]\n")
        new_lines.extend(missing_lines)

alacritty_file.parent.mkdir(parents=True, exist_ok=True)
with open(alacritty_file, "w", encoding="utf-8") as f:
    f.writelines(new_lines)
alacritty_selector_file.write_text(
    f'[general]\nimport = ["~/.config/alacritty/theme-{alacritty_mode}.toml"]\n',
    encoding="utf-8",
)


# ---------- Write Firefox/LibreWolf ----------
profile_root = Path.home() / ".config" / "librewolf" / "librewolf"
profile_dir = None

if profile_root.exists():
    for sub in profile_root.iterdir():
        if sub.is_dir() and (sub / "chrome").is_dir():
            profile_dir = sub
            break

if profile_dir:
    chrome_dir = profile_dir / "chrome"

    css_file = chrome_dir / "colors.css"

    fg_muted = auto_adjust(
        palette["foreground:"],
        step=(-40 if is_dark_theme else 40),
    )

    css_lines = [
        ":root {",
        f"  --uc-bg: {palette['background:']};",
        f"  --uc-fg: {palette['foreground:']};",
        f"  --uc-accent: {palette['selected:']};",
        f"  --uc-hover: {palette['border:']};",
        f"  --uc-hover-active: {palette['selected:']};",
        f"  --uc-bg-secondary: {palette['background-alt:']};",
        f"  --uc-fg-muted: {fg_muted};",
        f"  --uc-border: {palette['border:']};",
        "}",
    ]

    css_file.write_text("\n".join(css_lines), encoding="utf-8")

    # Themeboi extension colors
    # extension_dir = chrome_dir / "extension"
    # json_file = extension_dir / "colors.json"
    #
    # # Themeboi extension colors
    json_data = {
        "--uc-bg": palette["background:"],
        "--uc-fg": palette["foreground:"],
        "--uc-accent": palette["selected:"],
        "--uc-hover": palette["border:"],
        "--uc-hover-active": palette["selected:"],
        "--uc-bg-secondary": palette["background-alt:"],
        "--uc-fg-muted": fg_muted,
        "--uc-border": palette["border:"],
    }

    json_content = json.dumps(json_data, indent=2, ensure_ascii=False)

    json_files = [
        chrome_dir / "extension" / "colors.json",
        profile_dir
        / "browser-extension-data"
        / "themereload@subez.local"
        / "colors.json",
    ]

    last_json_file = None
    for json_file in json_files:
        json_file.parent.mkdir(parents=True, exist_ok=True)
        json_file.write_text(json_content, encoding="utf-8")
        print(f"JSON written to {json_file}")
        last_json_file = json_file

else:
    print("No LibreWolf profile found.")

# ---------- Write Umbriel ----------
umbriel_dir = Path.home() / ".config" / "umbriel"
umbriel_mode = "dark" if is_dark_theme else "light"
umbriel_theme_file = umbriel_dir / f"appearance-{umbriel_mode}.toml"
umbriel_selector_file = umbriel_dir / "appearance.toml"

umbriel_bg = hex_to_rgba8(palette["background:"])
umbriel_bg_alt = hex_to_rgba8(palette["background-alt:"])
umbriel_fg = hex_to_rgba8(palette["foreground:"])
umbriel_accent = hex_to_rgba8(system_colors["accent"])
umbriel_muted = hex_to_rgba8(system_colors["muted"])
umbriel_border = hex_to_rgba8(palette["border:"])

umbriel_theme_lines = [
    "# Generated from GTK by gtk.py",
    "[colors]",
    f'background = "{umbriel_bg}"',
    f'text_primary = "{umbriel_fg}"',
    f'text_muted = "{umbriel_muted}"',
    f'accent_primary = "{umbriel_accent}"',
    f'accent_secondary = "{umbriel_accent}"',
    f'insert_hint = "{hex_to_rgba8(system_colors["accent"], "66")}"',
    f'backdrop = "{umbriel_bg}"',
    "",
    "[colors.border]",
    f'focused = "{umbriel_accent}"',
    f'unfocused = "{umbriel_border}"',
    f'outer = "{umbriel_bg_alt}"',
    "",
    "[colors.title_bar]",
    f'background = "{umbriel_bg}"',
    f'background_unfocused = "{umbriel_bg_alt}"',
    f'text = "{umbriel_fg}"',
    f'text_unfocused = "{umbriel_muted}"',
    f'close = "{umbriel_accent}"',
    f'close_glyph = "{umbriel_bg}"',
    f'close_glyph_hover = "{umbriel_bg}"',
    f'maximize = "{umbriel_accent}"',
    f'maximize_glyph = "{umbriel_bg}"',
    f'maximize_glyph_hover = "{umbriel_bg}"',
    f'minimize = "{umbriel_accent}"',
    f'minimize_glyph = "{umbriel_bg}"',
    f'minimize_glyph_hover = "{umbriel_bg}"',
    "",
    "[colors.overview]",
    f'background_tint = "{hex_to_rgba8(palette["background-alt:"], "33")}"',
    f'workspace_background = "{hex_to_rgba8(palette["background-alt:"], "33")}"',
    f'badge = "{umbriel_accent}"',
    "",
    "[colors.tab_bar]",
    f'background = "{umbriel_bg_alt}"',
    f'text = "{umbriel_muted}"',
    f'active = "{umbriel_accent}"',
    f'active_text = "{umbriel_bg}"',
    f'active_unfocused = "{umbriel_border}"',
    f'active_unfocused_text = "{umbriel_fg}"',
    'urgent = "#FF6B6BFF"',
    f'urgent_text = "{umbriel_bg}"',
    "",
    "[input.cursor]",
    f'theme = "{"Graphite-light-cursors" if is_dark_theme else "Graphite-dark-cursors"}"',
    "",
]

umbriel_dir.mkdir(parents=True, exist_ok=True)
umbriel_theme_file.write_text("\n".join(umbriel_theme_lines), encoding="utf-8")
umbriel_selector_file.write_text(
    f'[include]\nfiles = ["appearance-{umbriel_mode}.toml"]\n',
    encoding="utf-8",
)
print(f"Umbriel theme written to {umbriel_theme_file}")

# ---------- Write Mako ----------
mako_dir = Path.home() / ".config" / "mako"
mako_mode = "dark" if is_dark_theme else "light"
mako_theme_file = mako_dir / f"theme-{mako_mode}"
mako_selector_file = mako_dir / "theme"

mako_bg = palette["background:"]
mako_fg = palette["foreground:"]
mako_accent = system_colors["accent"]
mako_border = palette["border:"]
mako_bg_alt = palette["background-alt:"]

mako_theme_lines = [
    "# Generated from GTK by gtk.py",
    f"background-color={mako_bg}F2",
    f"text-color={mako_fg}",
    f"border-color={mako_border}",
    f"progress-color={mako_accent}",
    f"progress-full-color={mako_bg_alt}",
    "",
    f"center-background-color={mako_bg}F2",
    f"center-text-color={mako_fg}",
    f"center-border-color={mako_border}",
    f"center-dismiss-button-background-color={mako_bg_alt}",
    f"center-dismiss-button-text-color={mako_fg}",
    f"center-dismiss-button-border-color={mako_border}",
    f"center-dismiss-button-hover-background-color={mako_accent}",
    f"center-dismiss-button-hover-text-color={mako_bg}",
    f"center-dismiss-button-hover-border-color={mako_accent}",
    "",
    "[actionable]",
    f"action-button-background-color={mako_bg_alt}",
    f"action-button-text-color={mako_fg}",
    f"action-button-border-color={mako_border}",
    f"action-button-hover-background-color={mako_accent}",
    f"action-button-hover-text-color={mako_bg}",
    f"action-button-hover-border-color={mako_accent}",
    "",
    '[summary~="log-.*"]',
    f"border-color={mako_accent}",
    "",
    "[urgency=critical]",
    f"progress-color=over {mako_bg}",
    "",
]

mako_dir.mkdir(parents=True, exist_ok=True)
mako_theme_file.write_text("\n".join(mako_theme_lines), encoding="utf-8")
mako_selector_file.write_text(
    f"include=~/.config/mako/theme-{mako_mode}\n",
    encoding="utf-8",
)
print(f"Mako theme written to {mako_theme_file}")
if shutil.which("makoctl"):
    subprocess.run(["makoctl", "reload"], check=False)

# ---------- Write Luciole ----------
luciole_dir = Path.home() / ".config" / "luciole"
luciole_file = luciole_dir / "colors.toml"

luciole_bg = palette["background:"]
luciole_fg = palette["foreground:"]
luciole_accent = system_colors["accent"]
luciole_muted = system_colors["muted"]
luciole_border = palette["border:"]
luciole_bg_alt = palette["background-alt:"]

luciole_lines = [
    "[colors]",
    f'primary = "{luciole_accent}"',
    f'on_primary = "{luciole_bg}"',
    f'primary_container = "{luciole_border}"',
    f'on_primary_container = "{luciole_fg}"',
    "",
    f'secondary = "{luciole_muted}"',
    f'on_secondary = "{luciole_bg}"',
    f'secondary_container = "{luciole_border}"',
    f'on_secondary_container = "{auto_adjust(luciole_fg, 20)}"',
    "",
    f'tertiary = "{auto_adjust(luciole_accent, 15)}"',
    f'on_tertiary = "{luciole_bg}"',
    f'tertiary_container = "{auto_adjust(luciole_border, 10)}"',
    f'on_tertiary_container = "{auto_adjust(luciole_fg, 10)}"',
    "",
    'error = "#FF6B6B"',
    f'on_error = "{luciole_bg}"',
    'error_container = "#93000A"',
    'on_error_container = "#FFDAD6"',
    "",
    f'surface = "{luciole_bg}"',
    f'surface_container_low = "{auto_adjust(luciole_bg, 3)}"',
    f'surface_container = "{auto_adjust(luciole_bg, 5)}"',
    f'surface_container_high = "{auto_adjust(luciole_bg, 8)}"',
    f'surface_container_highest = "{auto_adjust(luciole_bg, 12)}"',
    f'on_surface = "{luciole_fg}"',
    f'on_surface_variant = "{luciole_muted}"',
    "",
    f'outline_variant = "{luciole_border}"',
    f'hover = "{luciole_accent}"',
    f'on_hover = "{luciole_bg}"',
    'shadow = "#000000"',
    'scrim = "#000000"',
    "",
]

luciole_dir.mkdir(parents=True, exist_ok=True)
luciole_file.write_text("\n".join(luciole_lines), encoding="utf-8")
print(f"Luciole theme written to {luciole_file}")

# ---------- Print summary ----------
print("\n[HYPRLAND]")
for key, value in hypr_colors.items():
    print(f"{key:<10} = {value}")
print(f"Written to {hypr_lua_file}")
print(f"Written to {hyprlock_colors_file}")
print("\n[ROFI]")
print("\n".join(rofi_block))
print("\n[ALACRITTY]")
print(f"Written to {alacritty_file}")
print(f"Written to {alacritty_selector_file}")
print("\n[FIREFOX/LIBREWOLF]")
if profile_dir:
    print(f"Written to {css_file}")
    print(f"Written to {last_json_file}")
else:
    print("No LibreWolf/Firefox profile found.")
print("\n[UMBRIEL]")
print(f"Written to {umbriel_theme_file}")
print(f"Written to {umbriel_selector_file}")
print("\n[MAKO]")
print(f"Written to {mako_theme_file}")
print(f"Written to {mako_selector_file}")
print("\n[LUCIOLE]")
print(f"Written to {luciole_file}")
