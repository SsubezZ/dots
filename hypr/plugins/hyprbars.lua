hl.exec_cmd("hyprctl dismissnotify")

hl.plugin.load("/var/cache/hyprpm/subez/hyprland-plugins/hyprbars.so")

if hl.plugin.hyprbars ~= nil then
  local theme = require("themes.theme")
  local background = theme.background
  local accent = theme.accent

  hl.config({
    plugin = {
      hyprbars = {
        enabled = true,
        bar_color = background,
        ["col.text"] = accent,
        bar_blur = true,
        bar_height = 28,
        bar_title_enabled = true,
        bar_text_size = 10,
        bar_text_font = "OpenMono Nerd Font",
        bar_text_align = "left",
        bar_part_of_window = false,
        bar_precedence_over_border = true,
        bar_padding = 10,
        bar_button_padding = 5,
        on_double_click = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']],
      },
    },
  })

  -- Buttons (ordered right-to-left)
  local buttons = {
    {
      icon = "",
      action = "hyprctl dispatch 'hl.dsp.window.close()'",
    },
    {
      icon = "",
      action = "hyprctl dispatch 'hl.dsp.group.toggle()'",
    },
    {
      icon = "",
      action = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']],
    },
    {
      icon = "",
      action = [[hyprctl dispatch 'hl.dsp.window.float({ action = "toggle" })']],
    },
  }

  for _, btn in ipairs(buttons) do
    hl.plugin.hyprbars.add_button({
      bg_color = background,
      fg_color = accent,
      size = 20,
      icon = btn.icon,
      action = btn.action,
    })
  end

  local games = "cs2|SDL Application|steam_app_0|Minecraft.*|steam_app_.*|librewolf"

  hl.window_rule({
    name = "hyprbars-hide-unfocused",
    match = {
      focus = false,
    },
    ["hyprbars:no_bar"] = true,
  })

  hl.window_rule({
    name = "hyprbars-hide-games",
    match = {
      class = "^(" .. games .. ")$",
      focus = true,
    },
    ["hyprbars:no_bar"] = true,
  })
end
