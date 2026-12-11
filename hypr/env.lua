-- Toolkit backend variables
hl.env("GDK_BACKEND", "wayland,11, *")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- NVIDIA
-- hl.env("LIBVA_DRIVER_NAME", "nvidia")
-- hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
-- hl.env("NVD_BACKEND", "direct")
-- hl.env("__GL_GSYNC_ALLOWED", "1")
-- hl.env("__GL_VRR_ALLOWED", "1")
-- hl.env("GBM_BACKEND", "nvidia-drm")
-- hl.env("__NV_PRIME_RENDER_OFFLOAD", "1")
-- hl.env("__VK_LAYER_NV_optimus", "NVIDIA_only")

-- XDG specifications
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- Qt variables
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("QT_QPA_PLATFORMTHEME", "gtk3")
-- GTK variables
hl.env("GTK_THEME", "")

-- Firefox
hl.env("MOZ_DISABLE_RDD_SANDBOX", "1")
-- hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("EGL_PLATFORM", "wayland")
hl.env("MOZ_ENABLE_WAYLAND", "1")

-- Aquamarine
-- hl.env("AQ_NO_ATOMIC", "1")
-- hl.env("AQ_DRM_DEVICES", "/dev/dri/card1:/dev/dri/card0")
-- hl.env("AQ_DRM_DEVICES", "/dev/dri/card0:/dev/dri/card1")
-- hl.env("AQ_DRM_DEVICES", "/dev/dri/card1:/dev/dri/card2")
-- hl.env("AQ_DRM_DEVICES", "/dev/dri/card2:/dev/dri/card1")
-- hl.env("AQ_DRM_DEVICES", "$HOME/.config/hypr/amd:/$HOME/.config/hypr/nvidia")
-- hl.env("AQ_DRM_DEVICES", "$HOME/.config/hypr/nvidia:/$HOME/.config/hypr/amd")
-- hl.env("AQ_DRM_DEVICES", "$HOME/.config/hypr/amd")
-- hl.env("AQ_DRM_DEVICES", "$HOME/.config/hypr/nvidia")
-- hl.env("AQ_DRM_DEVICES", "/dev/dri/card0")
-- hl.env("AQ_DRM_DEVICES", "/dev/dri/card1")
-- hl.env("AQ_DRM_DEVICES", "/dev/dri/card2")
