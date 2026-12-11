-- Light theme colors and decoration values for Hyprland (Lua config).
local colors = {
  background = "rgb(FFFFFF)",
  foreground = "rgb(000000)",
  accent     = "rgb(464646)",
  border     = "rgba(F0F0F066)",
  muted      = "rgba(666666FF)",
}

hl.config({
  decoration = {
    blur               = {
      brightness = 1.75,
      contrast   = 0.75,
    },
    active_opacity     = 1,
    inactive_opacity   = 1,
    fullscreen_opacity = 1,
  },
})

return colors
