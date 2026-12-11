const DEFAULT_COLORS = {
  "--uc-bg": "#0F0F0F",
  "--uc-fg": "#FFFFFF",
  "--uc-accent": "#DDDDDD",
  "--uc-hover": "#2B2B2B",
  "--uc-hover-active": "#DDDDDD",
  "--uc-bg-secondary": "#0A0A0A",
  "--uc-fg-muted": "#FFFFFF",
  "--uc-border": "#2B2B2B",
  "--uc-transparent": "transparent",
};

const COLORS_URL = "http://127.0.0.1:8912/colors.json";

function buildTheme(colors) {
  const bg = colors["--uc-bg"];
  const fg = colors["--uc-fg"];
  const accent = colors["--uc-accent"];
  const hover = colors["--uc-hover"];
  const hoverActive = colors["--uc-hover-active"];
  const bgSecondary = colors["--uc-bg-secondary"];
  const border = colors["--uc-border"];

  return {
    colors: {
      // Window frame / tab strip
      frame: accent,
      frame_inactive: bg,

      // Toolbars
      toolbar: bg,
      toolbar_text: fg,
      toolbar_field: bgSecondary,
      toolbar_field_text: fg,
      toolbar_field_border: border,
      toolbar_field_focus: bgSecondary,
      toolbar_field_text_focus: fg,
      toolbar_field_border_focus: border,

      // Icons
      icons: fg,
      icons_attention: accent,

      // Tabs
      tab_background_text: fg,
      tab_background_separator: border,
      tab_text: bg,
      tab_selected: accent,
      tab_line: "transparent",
      tab_loading: accent,

      // Buttons / hover states
      button_background_hover: hover,
      button_background_active: hoverActive,

      // Popups / menus
      popup: bg,
      popup_text: fg,
      popup_border: border,
      popup_highlight: accent,
      popup_highlight_text: bg,

      // Sidebar
      sidebar: bg,
      sidebar_text: fg,
      sidebar_border: border,
      sidebar_highlight: accent,
      sidebar_highlight_text: bg,

      // New Tab Page
      ntp_background: bg,
      ntp_card_background: bgSecondary,
      ntp_text: fg,
    },
  };
}

let lastETag = "";
let lastModified = "";
let lastHash = "";

async function loadAndApplyTheme() {
  let shouldFetch = true;

  try {
    const headResp = await fetch(COLORS_URL, {
      method: "HEAD",
      cache: "no-store",
    });
    if (headResp.ok) {
      const newETag = headResp.headers.get("etag") || "";
      const newMod = headResp.headers.get("last-modified") || "";
      if (newETag === lastETag && newMod === lastModified) {
        shouldFetch = false; // no changes
      } else {
        lastETag = newETag;
        lastModified = newMod;
      }
    }
  } catch (e) {
    console.warn("[Themeboi] HEAD check failed:", e.message);
  }

  if (!shouldFetch) return;

  let colors = { ...DEFAULT_COLORS };

  try {
    const response = await fetch(COLORS_URL, { cache: "no-store" });
    if (response.ok) {
      const external = await response.json();
      colors = { ...colors, ...external };
      console.log("[Themeboi] Loaded updated colors:", external);
    } else {
      console.warn("[Themeboi] Server returned", response.status);
    }
  } catch (e) {
    console.warn("[Themeboi] Could not fetch colors.json:", e.message);
  }

  const currentHash = JSON.stringify(colors);
  if (currentHash !== lastHash) {
    lastHash = currentHash;
    const theme = buildTheme(colors);
    await browser.theme.update(theme);
    console.log("[Themeboi] Theme reapplied:", colors["--uc-accent"]);
  }
}

// Apply immediately
loadAndApplyTheme();

// Check for updates every 2 s (but only fetch if file changed)
setInterval(loadAndApplyTheme, 2000);
