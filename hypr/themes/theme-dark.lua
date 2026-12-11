-- Dark theme colors and decoration values for Hyprland (Lua config).
-- hyprlock still reads themes/theme.conf (Hyprlang), so that file is kept.
local colors = {
  background = "rgb(0F0F0F)",
  foreground = "rgb(FFFFFF)",
  accent     = "rgb(DDDDDD)",
  border     = "rgba(2B2B2B66)",
  muted      = "rgba(999999FF)",
}

hl.config({
  decoration = {
    blur               = {
      brightness = 1,
      contrast   = 2,
    },
    active_opacity     = 0.95,
    inactive_opacity   = 0.95,
    fullscreen_opacity = 1,
  },
})

hl.window_rule({ match = { fullscreen = true }, opaque = true })
hl.window_rule({ match = { class = "(Alacritty|com.mitchellh.ghostty|kitty|com.obsproject.Studio|gimp-.*|mpv|org.gnome.Loupe|swappy|gimp|foot)$" }, opaque = true })
hl.window_rule({ match = { class = "^(librewolf)", initial_title = "^(LibreWolf|LibreWolf Private Browsing|Picture-in-Picture)" }, opaque = true })
hl.window_rule({ match = { class = "^(librewolf|brave-browser)$" }, opaque = true })

return colors
