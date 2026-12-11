-- Monitors
require("monitors")

-- Theme
require("themes.theme")

-- Environment variables
require("env")

-- Startup apps
hl.on("hyprland.start", function()
  -- hl.exec_cmd("sleep 1 && $HOME/.config/scripts/theme/themechange.sh dark")
  -- hl.exec_cmd("sleep 0.5 && $HOME/.config/hypr/scripts/hyprpaper.sh")
  -- hl.exec_cmd("sleep 2 && hyprpm reload -nn && hyprctl reload config-only && hyprctl dismissnotify")
  hl.exec_cmd("swaybg -i Gits/wallpapers/mountain/mount_whitney_smooth.png")
  -- hl.exec_cmd("sleep 0.5 && hyprlock --quiet && waybar & (sleep 0.5 && roundframe)")
  hl.exec_cmd("~/Gits/roundframe/roundframe")
  -- hl.exec_cmd("hyprpaper")
  hl.exec_cmd("waybar -c ~/.config/waybar/config_hypr.jsonc")
  hl.exec_cmd("mako")
  -- hl.exec_cmd("udiskie")
  hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
  hl.exec_cmd("dbus-launch --exit-with-session XDG_CURRENT_DESKTOP")
  hl.exec_cmd("rofi-polkit-agent -theme ~/.config/rofi/scripts/rofi-polkit-agent.rasi")
  -- hl.exec_cmd("sway-audio-idle-inhibit")
  hl.exec_cmd("hypridle")
  -- hl.exec_cmd("~/.config/hypr/scripts/screen-share.sh")
  -- hl.exec_cmd("bluetoothctl power off")
  -- hl.exec_cmd("wl-gammarelay-rs run")
  hl.exec_cmd("xsettingsd")
  -- hl.exec_cmd("valent --gapplication-service")
  -- hl.exec_cmd("easyeffects --gapplication-service")
  hl.exec_cmd("wl-paste --type text --watch cliphist store")
  hl.exec_cmd("wl-paste --type image --watch cliphist store")
  -- hl.exec_cmd("cliphist wipe")
  hl.exec_cmd(
    "python3 -m http.server 8912 --directory ~/.config/librewolf/librewolf/8t24s9a3.default-default/chrome/extension --bind 127.0.0.1")
end)

-- Source files (plugin configs)
pcall(require, "plugins.hyprbars")
pcall(require, "plugins.dispatchers")

hl.config({
  input = {
    kb_layout          = "us",
    follow_mouse       = 1,
    touchpad           = {
      natural_scroll = true,
    },
    accel_profile      = "flat",
    numlock_by_default = true,
    sensitivity        = 0,
  },

  general = {
    gaps_in          = 5,
    gaps_out         = 10,
    border_size      = 3,
    layout           = "dwindle",
    resize_on_border = true,
    allow_tearing    = true,
    snap             = {
      enabled      = true,
      respect_gaps = true,
    },
  },

  decoration = {
    rounding       = 12,
    rounding_power = 2,
    dim_special    = 0.25,
    dim_around     = 0.75,

    blur           = {
      enabled           = true,
      size              = 12,
      passes            = 3,
      noise             = 0.05,
      vibrancy          = 0.0,
      vibrancy_darkness = 0.0,
      popups            = true,
      input_methods     = true,
      ignore_opacity    = true,
    },

    shadow         = {
      enabled      = false,
      range        = 15,
      render_power = 4,
    },
  },

  debug = {
    disable_logs = false,
    vfr          = true,
  },

  dwindle = {
    preserve_split = true,
  },

  master = {
    new_status = "slave",
  },

  gestures = {
    workspace_swipe_touch      = true,
    workspace_swipe_create_new = false,
  },

  group = {
    insert_after_current = false,

    groupbar = {
      height                    = 25,
      indicator_height          = 0,
      gradients                 = true,
      render_titles             = true,
      rounding                  = 12,
      gradient_rounding         = 6,
      gradient_round_only_edges = true,
      font_size                 = 15,
      gaps_in                   = 0,
      gaps_out                  = 2,
    },
  },

  misc = {
    force_default_wallpaper      = 0,
    disable_hyprland_logo        = true,
    disable_splash_rendering     = true,
    animate_manual_resizes       = true,
    animate_mouse_windowdragging = true,
    font_family                  = "Fira Code Nerd Font",
    vrr                          = 1,
    mouse_move_enables_dpms      = false,
    key_press_enables_dpms       = true,
    layers_hog_keyboard_focus    = true,
    on_focus_under_fullscreen    = 2,
    initial_workspace_tracking   = 0,
    enable_swallow               = true,
    swallow_regex                = "^(Alacritty|alacritty)$",
    swallow_exception_regex      = "(Yazi|nvim|wev|Neovim)(.*)$",
    allow_session_lock_restore   = true,
    enable_anr_dialog            = false,
  },

  binds = {
    scroll_event_delay     = 0,
    allow_workspace_cycles = true,
    allow_pin_fullscreen   = true,
  },

  cursor = {
    no_hardware_cursors = false,
    default_monitor     = "eDP-1",
    no_warps            = true,
  },

  render = {
    direct_scanout = 2,
  },

  ecosystem = {
    no_update_news      = true,
    no_donation_nag     = true,
    enforce_permissions = false,
  },
})

hl.window_rule({ match = { fullscreen = true }, no_shadow = true })
hl.window_rule({ match = { focus = false }, no_shadow = true })

-- Animations
hl.config({ animations = { enabled = true } })

hl.curve("windIn", { type = "bezier", points = { { 0.0, 0.5 }, { 0.0, 1.0 } } })
hl.curve("windOut", { type = "bezier", points = { { 0.0, 0.0 }, { 0.5, 1.0 } } })
hl.curve("wind", { type = "bezier", points = { { 0.0, 0.1 }, { 0.1, 1.0 } } })
hl.curve("layerIn", { type = "bezier", points = { { 0.1, 1.0 }, { 0.1, 1.0 } } })
hl.curve("layerOut", { type = "bezier", points = { { 0.1, 0.0 }, { 0.1, 1.0 } } })
hl.curve("workspaces", { type = "bezier", points = { { 0.1, 1 }, { 0, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })

hl.animation({ leaf = "windowsIn", enabled = true, speed = 4, bezier = "windIn", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 4, bezier = "windOut", style = "slide" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 6, bezier = "windIn", style = "slide" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 5, bezier = "layerIn", style = "slide" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 5, bezier = "layerOut", style = "slide" })
-- hl.animation({ leaf = "fade", enabled = false })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1, bezier = "linear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 3, bezier = "linear" })
hl.animation({ leaf = "fadeSwitch", enabled = true, speed = 10, bezier = "linear" })
hl.animation({ leaf = "fadeShadow", enabled = true, speed = 5, bezier = "linear" })
hl.animation({ leaf = "fadeDim", enabled = true, speed = 3, bezier = "linear" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1, bezier = "linear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 3, bezier = "linear" })
hl.animation({ leaf = "fadePopupsIn", enabled = true, speed = 1, bezier = "linear" })
hl.animation({ leaf = "fadePopupsOut", enabled = true, speed = 1, bezier = "linear" })
hl.animation({ leaf = "border", enabled = true, speed = 5, bezier = "linear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 10, bezier = "workspaces", style = "slide" })
hl.animation({ leaf = "specialWorkspaceIn", enabled = true, speed = 10, bezier = "workspaces", style = "slidevert" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 5, bezier = "windOut", style = "slidevert" })

-- Programs
local terminal       = "alacritty"
local fileManager    = "Nemo|nemo"
local fileManagercli = "yazi"
local browser        = "librewolf|LibreWolf"
local editor         = "nvim"
local clock          = "tty-clock -s -c -t -C 6"

-- Classes
local resources      = "net.nokyan.Resources"
local resources_alt  = "io.missioncenter.MissionCenter"
local loupe          = "org.gnome.Loupe"
local calculator     = "org.gnome.Calculator"
local qBittorrent    = "org.qbittorrent.qBittorrent|qBittorrent|qbittorrent"
local groupped       = "discord|org.telegram.desktop|com.viber.Viber|vesktop"
local gimp           = "gimp|gimp-.*|org.gimp.GIMP"

-- Window rules: connections
hl.window_rule({
  name  = "nm-connection-editor",
  match = { class = "^(nm-connection-editor)$" },
  float = true,
  size  = { "monitor_w*0.35", "monitor_h*0.35" },
})

hl.window_rule({
  name  = "blueman-manager",
  match = { class = "^(nm-connection-editor|blueman-manager|" .. calculator .. ")$" },
  float = true,
})

hl.window_rule({
  name  = "xdg-desktop-portal",
  match = { class = "^(xdg-desktop-portal-.*)$" },
  float = true,
})

hl.window_rule({
  name   = "resources",
  match  = { class = "^(" .. resources .. "|" .. resources_alt .. ")$" },
  float  = true,
  size   = { "monitor_w*0.75", "monitor_h*0.75" },
  center = true,
})

hl.window_rule({
  name   = "mpv",
  match  = { class = "^(mpv)$" },
  float  = true,
  size   = { "monitor_w*0.75", "monitor_h*0.75" },
  center = true,
})

hl.window_rule({
  name   = "Loupe",
  match  = { class = "^(" .. loupe .. ")$" },
  float  = true,
  size   = { "monitor_w*0.75", "monitor_h*0.75" },
  center = true,
})

-- GIMP
hl.window_rule({ match = { class = "^(file-.*|script-fu)$" }, float = true })
hl.window_rule({ match = { class = "^(" .. gimp .. ")$" }, opaque = true })
-- Calculator
hl.window_rule({ match = { class = "^(" .. calculator .. ")$" }, float = true })
-- qBittorrent
hl.window_rule({ match = { class = "^(" .. qBittorrent .. ")$" }, float = true })
-- Valent
hl.window_rule({ match = { class = "^(valent)$", title = "^(Messages|Notification)$" }, float = true })
hl.window_rule({ match = { class = "^(valent)$", title = "^(Messages|Notification)$" }, size = { "monitor_w*0.5", "monitor_h*0.5" } })
-- Viber
hl.window_rule({ match = { class = "^(com.viber.Viber)$", title = "^(ViberPC)$" }, float = true })
hl.window_rule({ match = { class = "^(com.viber.Viber)$", title = "^(ViberPC)$" }, pin = true })
hl.window_rule({ match = { class = "^(com.viber.Viber)$", title = "^(ViberPC)$" }, no_initial_focus = true })
hl.window_rule({ match = { class = "^(com.viber.Viber)$", title = "^(ViberPC)$" }, move = { "monitor_w*0.84", "monitor_h*0.15" } })

-- Steam
hl.window_rule({ match = { class = "^(steam)$" }, opaque = true })
hl.window_rule({ match = { class = "^(steam)$" }, no_blur = true })
hl.window_rule({ match = { class = "^(steam)$" }, force_rgbx = true })
-- Games
local games = "cs2|SDL Application|steam_app_0|Minecraft.*|steam_app_.*"
hl.window_rule({ match = { class = "^(" .. games .. ")$" }, fullscreen = true })
hl.window_rule({ match = { class = "^(" .. games .. ")$" }, opaque = true })
hl.window_rule({ match = { class = "^(" .. games .. ")$" }, no_blur = true })
hl.window_rule({ match = { class = "^(" .. games .. ")$" }, force_rgbx = true })
hl.window_rule({ match = { class = "^(" .. games .. ")$" }, center = true })
hl.window_rule({ match = { class = "^(" .. games .. ")$" }, decorate = false })
hl.window_rule({ match = { class = "^(hyprland-share-picker)$" }, float = true })
hl.window_rule({ match = { class = "^(.*.exe.*|steam_proton)$" }, opaque = true })
hl.window_rule({ match = { class = "^(.*.exe.*|steam_proton)$" }, no_blur = true })

-- Nemo
hl.window_rule({ match = { title = "^(.*Properties.*)$", class = "^(" .. fileManager .. ")$" }, float = true })

-- LibreWolf Picture-in-Picture
hl.window_rule({
  name             = "PIP",
  match            = { title = "^(Picture-in-Picture)$", class = "^(" .. browser .. ")$" },
  fullscreen_state = "0 2",
  size             = { "monitor_w*0.20", "monitor_h*0.20" },
  move             = { "monitor_w*0.79", "monitor_h*0.06" },
  float            = true,
  pin              = true,
  no_initial_focus = true,
  animation        = "popin 90%",
  suppress_event   = "fullscreen maximize",
})

-- xwaylandvideobridge
hl.window_rule({ match = { class = "^(xwaylandvideobridge)$" }, opacity = "0.0 override" })
hl.window_rule({ match = { class = "^(xwaylandvideobridge)$" }, no_anim = true })
hl.window_rule({ match = { class = "^(xwaylandvideobridge)$" }, no_initial_focus = true })
hl.window_rule({ match = { class = "^(xwaylandvideobridge)$" }, max_size = "1 1" })
hl.window_rule({ match = { class = "^(xwaylandvideobridge)$" }, no_blur = true })

-- idleinhibit
-- hl.window_rule({ match = { class = ".*" }, idle_inhibit = "fullscreen" })

-- Associate monitors with workspaces
hl.workspace_rule({ workspace = "1", monitor = "eDP-1", default = true })
hl.workspace_rule({ workspace = "2", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "3", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "4", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "5", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "6", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "7", monitor = "HDMI-A-1", default = true })
hl.workspace_rule({ workspace = "8", monitor = "HDMI-A-1" })
hl.workspace_rule({ workspace = "9", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "10", monitor = "HDMI-A-1" })

-- Workspace rules
hl.on("workspace.created", function(ws)
  if ws.addressable_name == "special:magic" and ws.is_empty then
    hl.exec_cmd(terminal)
  end
end)
hl.workspace_rule({ workspace = "special:mission_control", gaps_out = 50, gaps_in = 20 })
hl.workspace_rule({ workspace = "special:overview", gaps_out = 50, gaps_in = 50, monitor = "eDP-1" })

hl.window_rule({ match = { class = "^(Spotify|spotify)$" }, workspace = "8" })
hl.window_rule({ match = { class = "^(org.strawberrymusicplayer.strawberry)$" }, workspace = "8" })
hl.window_rule({ match = { class = "^(com.github.neithern.g4music)$" }, workspace = "8" })
hl.window_rule({ match = { class = "^(" .. gimp .. ")$" }, workspace = "4" })
hl.window_rule({ match = { class = "^(org.inkscape.Inkscape)$" }, workspace = "4" })
hl.window_rule({ match = { class = "^(pinta)$" }, workspace = "4" })
hl.window_rule({ match = { class = "^(com.obsproject.Studio)$" }, workspace = "9" })
hl.window_rule({ match = { class = "^(discord|vesktop)$" }, workspace = "6" })
hl.window_rule({ match = { class = "^(org.telegram.desktop)$" }, workspace = "6" })
hl.window_rule({ match = { class = "^(com.viber.Viber)$" }, workspace = "6" })
hl.window_rule({ match = { class = "^(steam)$" }, workspace = "5" })
hl.window_rule({ match = { class = "^(lutris)$" }, workspace = "5" })
hl.window_rule({ match = { class = "^(" .. games .. ")$" }, workspace = "5" })
hl.window_rule({ match = { class = "^(.*.exe.*|steam_proton)$" }, workspace = "5" })
hl.window_rule({ match = { class = "^(steam)$", title = "^(Game Servers)$" }, workspace = "special:magic2" })
hl.window_rule({ match = { class = "^(epicgameslauncher.exe)$" }, workspace = "5" })
hl.window_rule({ match = { class = "^(" .. groupped .. ")$" }, group = "set" })

-- Fullscreen 1 indicator
hl.window_rule({ match = { fullscreen = true }, opaque = true })
hl.window_rule({ match = { fullscreen = true, class = "^(Alacritty)$" }, force_rgbx = true })
hl.window_rule({ match = { fullscreen = true, class = "^(" .. browser .. ")$" }, force_rgbx = true })
hl.window_rule({ match = { fullscreen = true, class = "^(btop)$" }, force_rgbx = true })
hl.window_rule({ match = { fullscreen = true }, border_color = "rgba(A6ECF4FF) rgba(A6ECF455)" })

-- Layer rules
hl.layer_rule({ match = { namespace = "rofi" }, no_screen_share = false })
hl.layer_rule({ match = { namespace = "^(waybar)$" }, no_screen_share = false })
hl.layer_rule({ match = { namespace = "^(swaync-control-center)$" }, no_screen_share = false })
hl.layer_rule({ match = { namespace = "waybar|one|two" }, blur = true })
hl.layer_rule({ match = { namespace = "waybar" }, blur_popups = true })
hl.layer_rule({ match = { namespace = "rofi" }, blur = true })
hl.layer_rule({ match = { namespace = "waybar" }, ignore_alpha = 0.7 })
hl.layer_rule({ match = { namespace = "rofi" }, ignore_alpha = 0.7 })
hl.layer_rule({ match = { namespace = "swaync-notification-window" }, ignore_alpha = 0.7 })
hl.layer_rule({ match = { namespace = "swaync-control-center" }, ignore_alpha = 0.7 })
hl.layer_rule({ match = { namespace = "notifications" }, ignore_alpha = 0.7 })
hl.layer_rule({ match = { namespace = "mako-center" }, ignore_alpha = 0.7 })
hl.layer_rule({ match = { namespace = "notifications" }, blur = true })
hl.layer_rule({ match = { namespace = "mako-center" }, blur = true })
hl.layer_rule({ match = { namespace = "swaync-notification-window" }, blur = true })
hl.layer_rule({ match = { namespace = "swaync-control-center" }, blur = true })
hl.layer_rule({ match = { namespace = "hyprpaper|wallpaper" }, animation = "fade" })
hl.layer_rule({ match = { namespace = "waybar" }, animation = "slide" })
hl.layer_rule({ match = { namespace = "rofi" }, animation = "slide top" })
hl.layer_rule({ match = { namespace = "swaync-control-center" }, animation = "slide top" })
hl.layer_rule({ match = { namespace = "swaync-notification-window" }, animation = "slide" })
hl.layer_rule({ match = { namespace = "selection|wayfreeze" }, no_anim = true })
hl.layer_rule({ match = { namespace = "hyprpicker" }, no_anim = true })
hl.window_rule({ match = { class = "^(ueberzugpp_(\\d|\\w)+)$" }, animation = "popin 99%" })
hl.layer_rule({ match = { namespace = "swaync-notification-window" }, above_lock = 1 })

-- Programs
hl.bind("SUPER + Q", hl.dsp.exec_cmd(terminal))
hl.bind("SUPER + W", hl.dsp.exec_cmd(browser))
hl.bind("SUPER + SHIFT + W",
  hl.dsp.exec_cmd("$HOME/.config/rofi/scripts/rofi.sh $HOME/.config/rofi/scripts/web-search.sh"))
hl.bind("SUPER + CTRL + W",
  hl.dsp.exec_cmd("$HOME/.config/rofi/scripts/rofi.sh $HOME/.config/rofi/scripts/web-bookmarks.sh"))
hl.bind("SUPER + E", hl.dsp.exec_cmd(fileManager))
hl.bind("SUPER + SHIFT + E", hl.dsp.exec_cmd(terminal .. " -e " .. fileManagercli))
hl.bind("SUPER + CTRL + E", hl.dsp.exec_cmd("$HOME/.config/rofi/scripts/rofi.sh $HOME/.config/rofi/scripts/finder.sh"))
hl.bind("XF86Presentation", hl.dsp.exec_cmd(terminal .. ' --title="Neovim" -e ' .. editor))
hl.bind("XF86Calculator", hl.dsp.exec_cmd(terminal .. ' --title="Neovim" -e ' .. editor))

-- Functional binds
hl.bind("SUPER + Z", hl.dsp.exec_cmd("makoctl center toggle"))
hl.bind("SUPER + SHIFT + Z", hl.dsp.exec_cmd("makoctl center close"))
hl.bind("SUPER + ALT + Z", hl.dsp.exec_cmd("makoctl dismiss -c"))
hl.bind("SUPER + C", hl.dsp.window.close())
hl.bind("SUPER + SHIFT + C", hl.dsp.window.kill())
hl.bind("SUPER + D", hl.dsp.window.float())
hl.bind("SUPER + D", hl.dsp.window.center())
hl.bind("SUPER + D", hl.dsp.window.set_prop({ prop = "dim_around", value = "0" }))
hl.bind("SUPER + SHIFT + D", hl.dsp.window.set_prop({ prop = "dim_around", value = "1" }))
hl.bind("SUPER + X", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + SHIFT + X", hl.dsp.window.resize(), { mouse = true })
hl.bind("SUPER + M", hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" }))
hl.bind("SUPER + SHIFT + M", hl.dsp.window.set_prop({ prop = "force_rgbx", value = "toggle" }))
hl.bind("SUPER + CTRL + M", hl.dsp.window.set_prop({ prop = "dim_around", value = "toggle" }))
hl.bind("SUPER + ALT + M", hl.dsp.window.pseudo())
hl.bind("SUPER + R", hl.dsp.layout("swapsplit"))
hl.bind("SUPER + SHIFT + R", hl.dsp.layout("togglesplit"))
hl.bind("SUPER + CTRL + R", hl.dsp.workspace.swap_monitors({ monitor1 = "eDP-1", monitor2 = "HDMI-A-1" }))
hl.bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind("SUPER + F", hl.dsp.exec_cmd("swaync-client -cp"))
hl.bind("SUPER + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind("SUPER + CTRL + F", hl.dsp.window.fullscreen_state({ action = "set", internal = 0, client = 2 }))
hl.bind("SUPER + T", hl.dsp.window.float({ action = "set" }))
hl.bind("SUPER + T", hl.dsp.window.pin())
hl.bind("SUPER + SHIFT + T", hl.dsp.window.toggle_swallow())
hl.bind("SUPER + XF86PowerOff", hl.dsp.exit())
hl.bind("SUPER + L", hl.dsp.exec_cmd("hyprlock --quiet"))

hl.bind("SUPER + CTRL + D", hl.dsp.window.fullscreen_state({ action = "set", internal = 0, client = 0 }))
hl.bind("SUPER + CTRL + D", hl.dsp.window.float({ action = "set" }))
hl.bind("SUPER + CTRL + D", function()
  local m = hl.get_active_monitor()
  if m then
    hl.dispatch(hl.dsp.window.resize({ x = m.width, y = m.height }))
  end
end)
hl.bind("SUPER + CTRL + D", hl.dsp.window.center())

-- Waybar toggle
hl.bind("SUPER + SHIFT + O", hl.dsp.exec_cmd("pkill -SIGUSR1 waybar"))
hl.bind("SUPER + O", hl.dsp.exec_cmd("pkill waybar || waybar -c ~/.config/waybar/config_hypr.jsonc"))

-- Group
hl.bind("SUPER + G", hl.dsp.group.toggle())
hl.bind("SUPER + SHIFT + G", hl.dsp.window.move({ out_of_group = true }))
hl.bind("SUPER + ALT + TAB", hl.dsp.group.next())
hl.bind("SUPER + ALT + SHIFT + TAB", hl.dsp.group.prev())

-- Rofi
hl.env("ROFI", os.getenv("HOME") .. "/.config/rofi/scripts/rofi.sh")
local ROFI = os.getenv("HOME") .. "/.config/rofi/scripts/rofi.sh"
-- hl.bind("SUPER + Super_L", hl.dsp.exec_cmd("pgrep rofi; pkill -x rofi"))
hl.bind("SUPER + A",
  hl.dsp.exec_cmd(ROFI ..
    " \"rofi -show-icons -show drun -modi run,drun,filebrowser -theme-str 'listview {columns: 2;}'\""))
hl.bind("ALT + grave",
  hl.dsp.exec_cmd(ROFI ..
    " \"rofi -show-icons -show window -modi window -theme-str 'window {width: 600px;} listview {columns: 1;}'\""))
hl.bind("XF86PowerOff", hl.dsp.exec_cmd(ROFI .. " $HOME/.config/rofi/scripts/power-menu.sh"))
hl.bind("SUPER + J",
  hl.dsp.exec_cmd(ROFI ..
    " \"rofi -theme-str 'configuration {show-icons: false;} window { width: 250px;} listview {columns: 1;} element-text {vertical-align: 0.50; horizontal-align: 0.50;} inputbar {enabled: false;}' -modes out:$HOME/.config/rofi/scripts/sound-output-port.sh,in:$HOME/.config/rofi/scripts/sound-input-port.sh -show out\""))
hl.bind("SUPER + SHIFT + J",
  hl.dsp.exec_cmd(ROFI ..
    " \"rofi -theme-str 'configuration {show-icons: false;} window {width: 600px;} listview {columns: 1;} element-text {vertical-align: 0.50; horizontal-align: 0.50;} inputbar {enabled: false;}' -modes outs:$HOME/.config/rofi/scripts/sound-output.sh,ins:$HOME/.config/rofi/scripts/sound-input.sh -show outs\""))
hl.bind("SUPER + bracketleft",
  hl.dsp.exec_cmd(ROFI .. " $(find $HOME/Gits/curd/releases -type f -name \"curd\" -executable | sort -V | tail -n 1)"))
hl.bind("SUPER + bracketright", hl.dsp.exec_cmd(ROFI .. " lobster --rofi", { workspace = "special:lobster" }))
hl.bind("SUPER + SHIFT + bracketleft", hl.dsp.exec_cmd(ROFI .. " ani-cli --rofi -q 1080"))
hl.bind("SUPER + V", hl.dsp.exec_cmd(ROFI .. " $HOME/.config/rofi/scripts/cliphist-rofi.sh"))
hl.bind("SUPER + XF86Presentation", hl.dsp.exec_cmd(ROFI .. " $HOME/.config/rofi/scripts/nitrosense.sh"))
hl.bind("SUPER + SHIFT + XF86Presentation",
  hl.dsp.exec_cmd(ROFI .. " $HOME/.config/rofi/scripts/power-profiles-daemon.sh"))
-- Utils/Reset
hl.bind("SUPER + F2", hl.dsp.exec_cmd("~/.config/scripts/theme/themechange.sh"))
hl.bind("SUPER + CTRL + F2", hl.dsp.exec_cmd(ROFI .. " \"$HOME/.config/rofi/scripts/theme.sh\""))
hl.bind("SUPER + p",
  hl.dsp.exec_cmd(
    [[hyprctl eval 'hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto", scale = 1.0, mirror = "eDP-1" })']]))
hl.bind("SUPER + SHIFT + p",
  hl.dsp.exec_cmd(
    [[hyprctl eval 'hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto-left", scale = 1.0 })']]))
hl.bind("SUPER + ALT + p",
  hl.dsp.exec_cmd([[hyprctl eval 'hl.monitor({ output = "HDMI-A-1", disabled = true })']]))

-- Numpad
local N1, N2, N3 = "KP_End", "KP_Down", "KP_Next"
local N4, N5, N6 = "KP_Left", "KP_Begin", "KP_Right"
local N7, N8, N9 = "KP_Home", "KP_Up", "KP_Prior"

-- Focus windows
hl.bind("SUPER + left", hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + right", hl.dsp.focus({ direction = "right" }))
hl.bind("SUPER + up", hl.dsp.focus({ direction = "up" }))
hl.bind("SUPER + down", hl.dsp.focus({ direction = "down" }))

-- Focus monitors
hl.bind("SUPER + ALT + TAB", hl.dsp.focus({ monitor = "+1" }))
hl.bind("SUPER + ALT + left", hl.dsp.focus({ monitor = "HDMI-A-1" }))
hl.bind("SUPER + ALT + right", hl.dsp.focus({ monitor = "eDP-1" }))

-- Move windows
hl.bind("SUPER + SHIFT + left", hl.dsp.window.move({ direction = "left" }))
hl.bind("SUPER + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind("SUPER + SHIFT + up", hl.dsp.window.move({ direction = "up" }))
hl.bind("SUPER + SHIFT + down", hl.dsp.window.move({ direction = "down" }))
hl.bind("SUPER + ALT + SHIFT + left", hl.dsp.window.move({ monitor = "HDMI-A-1" }))
hl.bind("SUPER + ALT + SHIFT + right", hl.dsp.window.move({ monitor = "eDP-1" }))

-- Swap windows
hl.bind("SUPER + SHIFT + " .. N1, hl.dsp.window.swap({ direction = "left" }))
hl.bind("SUPER + SHIFT + " .. N1, hl.dsp.window.swap({ direction = "down" }))
hl.bind("SUPER + SHIFT + " .. N2, hl.dsp.window.swap({ direction = "down" }))
hl.bind("SUPER + SHIFT + " .. N3, hl.dsp.window.swap({ direction = "right" }))
hl.bind("SUPER + SHIFT + " .. N3, hl.dsp.window.swap({ direction = "down" }))
hl.bind("SUPER + SHIFT + " .. N4, hl.dsp.window.swap({ direction = "left" }))
hl.bind("SUPER + SHIFT + " .. N6, hl.dsp.window.swap({ direction = "right" }))
hl.bind("SUPER + SHIFT + " .. N7, hl.dsp.window.swap({ direction = "left" }))
hl.bind("SUPER + SHIFT + " .. N7, hl.dsp.window.swap({ direction = "up" }))
hl.bind("SUPER + SHIFT + " .. N8, hl.dsp.window.swap({ direction = "up" }))
hl.bind("SUPER + SHIFT + " .. N9, hl.dsp.window.swap({ direction = "right" }))
hl.bind("SUPER + SHIFT + " .. N9, hl.dsp.window.swap({ direction = "up" }))

-- Cycle windows
hl.bind("ALT + TAB", hl.dsp.window.cycle_next({ next = true }), { repeating = true })
hl.bind("ALT + SHIFT + TAB", hl.dsp.window.cycle_next({ next = false }), { repeating = true })

-- Switch workspaces
for i = 1, 10 do
  local key = i % 10
  hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = i }))
  hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
  hl.bind("SUPER + CTRL + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end
hl.bind("SUPER + CTRL + left", hl.dsp.window.move({ workspace = "r-1" }))
hl.bind("SUPER + CTRL + right", hl.dsp.window.move({ workspace = "r+1" }))

-- Special workspace
hl.bind("SUPER + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind("SUPER + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind("SUPER + CTRL + S", hl.dsp.workspace.toggle_special("magic2"))
hl.bind("SUPER + CTRL + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic2" }))

-- Scroll through existing workspaces
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Scroll through existing windows
hl.bind("SUPER + SHIFT + mouse_down", hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + SHIFT + mouse_up", hl.dsp.focus({ direction = "right" }))

-- Move/resize windows
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind("SUPER + mouse:275", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:276", hl.dsp.window.resize(), { mouse = true })
hl.bind("SUPER + " .. N1, hl.dsp.window.resize({ x = -25, y = 25, relative = true }), { repeating = true })
hl.bind("SUPER + " .. N2, hl.dsp.window.resize({ x = 0, y = 25, relative = true }), { repeating = true })
hl.bind("SUPER + " .. N3, hl.dsp.window.resize({ x = 25, y = 25, relative = true }), { repeating = true })
hl.bind("SUPER + " .. N4, hl.dsp.window.resize({ x = -25, y = 0, relative = true }), { repeating = true })
hl.bind("SUPER + " .. N5, hl.dsp.window.center(), { repeating = true })
hl.bind("SUPER + " .. N6, hl.dsp.window.resize({ x = 25, y = 0, relative = true }), { repeating = true })
hl.bind("SUPER + " .. N7, hl.dsp.window.resize({ x = -25, y = -25, relative = true }), { repeating = true })
hl.bind("SUPER + " .. N8, hl.dsp.window.resize({ x = 0, y = -25, relative = true }), { repeating = true })
hl.bind("SUPER + " .. N9, hl.dsp.window.resize({ x = 25, y = -25, relative = true }), { repeating = true })

-- Backlight control
hl.bind("XF86MonBrightnessUp",
  hl.dsp.exec_cmd("~/.config/scripts/osd.sh brightness up || brightnessctl set 5%+"),
  { repeating = true })
hl.bind("XF86MonBrightnessDown",
  hl.dsp.exec_cmd("~/.config/scripts/osd.sh brightness down || brightnessctl set 5%-"),
  { repeating = true })

-- Audio control
hl.bind("XF86AudioRaiseVolume",
  hl.dsp.exec_cmd(
    "~/.config/scripts/osd.sh volume sink up || wpctl set-volume -l \"2.0\" @DEFAULT_AUDIO_SINK@ 1%+"),
  { repeating = true })
hl.bind("XF86AudioLowerVolume",
  hl.dsp.exec_cmd(
    "~/.config/scripts/osd.sh volume sink down || wpctl set-volume -l \"2.0\" @DEFAULT_AUDIO_SINK@ 1%-"),
  { repeating = true })
hl.bind("XF86AudioMute",
  hl.dsp.exec_cmd(
    "~/.config/scripts/osd.sh volume sink mute || wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
  { locked = true })
hl.bind("ALT + XF86AudioRaiseVolume",
  hl.dsp.exec_cmd(
    "~/.config/scripts/osd.sh volume source up || wpctl set-volume -l \"1.0\" @DEFAULT_AUDIO_SOURCE@ 1%+"),
  { repeating = true })
hl.bind("ALT + XF86AudioLowerVolume",
  hl.dsp.exec_cmd(
    "~/.config/scripts/osd.sh volume source down || wpctl set-volume -l \"1.0\" @DEFAULT_AUDIO_SOURCE@ 1%-"),
  { repeating = true })
hl.bind("ALT + XF86AudioMute",
  hl.dsp.exec_cmd("~/.config/scripts/osd.sh volume source mute || wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
  { locked = true })
hl.bind("SUPER + CTRL + grave",
  hl.dsp.exec_cmd("~/.config/scripts/osd.sh volume source mute || wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
  { locked = true })

-- Media control
hl.bind("SHIFT + XF86AudioRaiseVolume", hl.dsp.exec_cmd("playerctl --player=%any,firefox volume 0.05+"),
  { repeating = true })
hl.bind("SHIFT + XF86AudioLowerVolume", hl.dsp.exec_cmd("playerctl --player=%any,firefox volume 0.05-"),
  { repeating = true })
hl.bind("CTRL + SHIFT + XF86AudioRaiseVolume", hl.dsp.exec_cmd("playerctl --player=firefox,%any volume 0.05+"),
  { repeating = true })
hl.bind("CTRL + SHIFT + XF86AudioLowerVolume", hl.dsp.exec_cmd("playerctl --player=firefox,%any volume 0.05-"),
  { repeating = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl --player=%any,firefox previous"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl --player=%any,firefox next"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl --player=%any,firefox play-pause"), { locked = true })
hl.bind("ALT + XF86AudioPlay", hl.dsp.exec_cmd("playerctl --player=%any,firefox shuffle toggle"), { locked = true })
hl.bind("SHIFT + XF86AudioPrev", hl.dsp.exec_cmd("playerctl --player=firefox,%any previous"), { locked = true })
hl.bind("SHIFT + XF86AudioNext", hl.dsp.exec_cmd("playerctl --player=firefox,%any next"), { locked = true })
hl.bind("SHIFT + XF86AudioPlay", hl.dsp.exec_cmd("playerctl --player=firefox,%any play-pause"), { locked = true })

-- Screenshot
hl.bind("PRINT", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenshot_hypr.sh screen"), { locked = true })
hl.bind("SHIFT + PRINT", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenshot_hypr.sh area"))
hl.bind("SUPER + PRINT", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenshot_hypr.sh active"))
hl.bind("SUPER + SHIFT + PRINT", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenshot_hypr.sh screens"))
hl.bind("SUPER + K", hl.dsp.exec_cmd("$HOME/.config/scripts/ocr.sh"))

-- Color picker
hl.bind("SUPER + H", hl.dsp.exec_cmd("$HOME/.config/scripts/colorpicker.sh hex"))
hl.bind("SUPER + SHIFT + H", hl.dsp.exec_cmd("$HOME/.config/scripts/colorpicker.sh rgb"))
hl.bind("SUPER + CTRL + H", hl.dsp.exec_cmd("$HOME/.config/scripts/colorpicker.sh hsv"))

-- Emoji
hl.bind("SUPER + N", hl.dsp.exec_cmd(ROFI .. " bemoji -n -t"))

hl.bind("XF86Display", hl.dsp.exec_cmd("sleep 1 && hyprctl dispatch dpms HDMI-A-1"), { locked = true })

hl.bind("Caps_Lock",
  hl.dsp.exec_cmd(
    "notify-send -a OSD -u low -t 1500 -h string:x-canonical-private-synchronous:OSD -i input-keyboard-symbolic 'Caps Lock' 'Toggled'"),
  { release = true, ignore_mods = true })
hl.bind("Num_Lock",
  hl.dsp.exec_cmd(
    "notify-send -a OSD -u low -t 1500 -h string:x-canonical-private-synchronous:OSD -i input-keyboard-symbolic 'Num Lock' 'Toggled'"),
  { release = true, ignore_mods = true })

hl.bind("XF86TouchpadOff",
  hl.dsp.exec_cmd(
    "notify-send -a OSD -u low -t 1500 -h string:x-canonical-private-synchronous:OSD -i input-touchpad-symbolic 'Touchpad' 'OFF'"),
  { release = true, ignore_mods = true })
hl.bind("XF86TouchpadOn",
  hl.dsp.exec_cmd(
    "notify-send -a OSD -u low -t 1500 -h string:x-canonical-private-synchronous:OSD -i input-touchpad-symbolic 'Touchpad' 'ON'"),
  { release = true, ignore_mods = true })
hl.bind("XF86RFKill",
  hl.dsp.exec_cmd(
    "notify-send -a OSD -u low -t 1500 -h string:x-canonical-private-synchronous:OSD -i network-wireless-offline-symbolic 'Radio Kill' 'Toggled'"),
  { release = true, ignore_mods = true })

-- Ghostty
local terminal2 = "ghostty --gtk-single-instance=true"
hl.bind("SUPER + SHIFT + Q", hl.dsp.exec_cmd(terminal2))
hl.bind("SHIFT + XF86Presentation", hl.dsp.exec_cmd(terminal2 .. ' --title="Neovim" -e ' .. editor))

-- roundframe
hl.layer_rule({ match = { namespace = "roundframe.*" }, ignore_alpha = 0.7 })
hl.layer_rule({ match = { namespace = "roundframe.*" }, blur = true })
hl.layer_rule({ match = { namespace = "roundframe.*" }, xray = true })
hl.layer_rule({ match = { namespace = "roundframe" }, xray = true })
hl.layer_rule({ match = { namespace = "waybar" }, xray = true })
hl.layer_rule({ match = { namespace = "roundframe.*" }, animation = "slide" })
hl.layer_rule({ match = { namespace = "roundframe-top-left" }, animation = "slide left" })
hl.layer_rule({ match = { namespace = "roundframe-bottom-left" }, animation = "slide left" })
hl.layer_rule({ match = { namespace = "roundframe-top-right" }, animation = "slide right" })
hl.layer_rule({ match = { namespace = "roundframe-bottom-right" }, animation = "slide right" })

hl.layer_rule({ match = { namespace = "wofi" }, blur = true })
hl.layer_rule({ match = { namespace = "wofi" }, ignore_alpha = 0 })

hl.layer_rule({ match = { namespace = "ironbar" }, order = 3 })
hl.layer_rule({ match = { namespace = "waybar" }, order = 3 })
hl.layer_rule({ match = { namespace = "roundframe-.*" }, order = 2 })
hl.layer_rule({ match = { namespace = "roundframe" }, order = 2 })

hl.layer_rule({ match = { namespace = "ironbar" }, animation = "slide top" })
hl.layer_rule({ match = { namespace = "ironbar" }, ignore_alpha = 0 })
hl.layer_rule({ match = { namespace = "ironbar" }, blur = true })

-- Gestures
hl.gesture({ fingers = 2, direction = "pinchin", mods = "SUPER", action = "float", mode = "float" })
hl.gesture({ fingers = 2, direction = "pinchout", mods = "SUPER", action = "float", mode = "tile" })
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 4, direction = "up", scale = 1.5, action = "fullscreen" })
hl.gesture({ fingers = 4, direction = "down", scale = 1.5, action = "float", mode = "tile" })
hl.gesture({ fingers = 3, direction = "swipe", mods = "SUPER", action = "move" })
hl.gesture({ fingers = 3, direction = "swipe", mods = "ALT", action = "resize" })
hl.gesture({ fingers = 4, direction = "swipe", scale = 1.5, action = "move" })
hl.gesture({ fingers = 4, direction = "swipe", mods = "SUPER", scale = 1.5, action = "resize" })

-- Share picker
hl.layer_rule({ match = { namespace = "ch.wysbd.hyprland-preview-share-picker" }, animation = "popin 95%" })
hl.layer_rule({ match = { namespace = "ch.wysbd.hyprland-preview-share-picker" }, blur = true })
hl.layer_rule({ match = { namespace = "ch.wysbd.hyprland-preview-share-picker" }, ignore_alpha = 0.7 })
