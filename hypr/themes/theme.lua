-- Active Hyprland theme. Switch by changing the require below.
local c = require("themes.theme-dark")

hl.config({
  general = {
    col = {
      active_border   = c.accent,
      inactive_border = c.border,
    },
  },

  group = {
    col = {
      border_active   = c.accent,
      border_inactive = c.border,
    },
    groupbar = {
      col                 = {
        active   = c.accent,
        inactive = c.background,
      },
      text_color          = c.background,
      text_color_inactive = c.accent,
    },
  },

  decoration = {
    shadow = {
      color          = c.accent,
      color_inactive = c.border,
    },
  },

  misc = {
    background_color = c.background,
  },
})

-- Return the active palette so other modules (e.g. plugins/hyprbars.lua) can
-- theme themselves from the same colors. require() caches this, so they get
-- the palette of whichever theme is active above.
return c
