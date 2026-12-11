#!/usr/bin/env bash

sleep 0.25

if [ -z "$XDG_PICTURES_DIR" ]; then
  XDG_PICTURES_DIR="$HOME/Pictures"
fi

save_dir="${2:-$XDG_PICTURES_DIR/Screenshots}"
save_file=$(date '+%F_%T_%3N').png
full_path="$save_dir/$save_file"
mkdir -p "$save_dir"

print_error() {
  cat <<EOF
    ./screenshot_hypr.sh <action>
    ...valid actions are...
        area     : snip selected area
        window   : snip selected window
        active   : snip active window
        screen   : snip current screen/output
        screens  : snip all screens/outputs
EOF
}

freeze_start() {
  wayfreeze --hide-cursor &
  FREEZE_PID=$!
  sleep 0.15
}

freeze_stop() {
  if [ -n "$FREEZE_PID" ]; then
    kill "$FREEZE_PID" 2>/dev/null
    wait "$FREEZE_PID" 2>/dev/null
    unset FREEZE_PID
  fi
}

# Window-aware picker, following grimblast's area logic.
# Sets TARGET_GEOM (region) and TARGET_WINDOW (foreign toplevel id, if a window was picked).
select_target() {
  local mode="$1" fullscreen_workspaces workspaces windows rects choice args

  TARGET_GEOM=""
  TARGET_WINDOW=""

  fullscreen_workspaces=$(hyprctl workspaces -j | jq -r 'map(select(.hasfullscreen) | .id)')
  workspaces=$(hyprctl monitors -j | jq -r '[(foreach .[] as $monitor (0; if $monitor.specialWorkspace.name == "" then $monitor.activeWorkspace else $monitor.specialWorkspace end)).id]')
  windows=$(hyprctl clients -j | jq -c \
    --argjson workspaces "$workspaces" \
    --argjson fullscreenWorkspaces "$fullscreen_workspaces" \
    'map(select(([.workspace.id] | inside($workspaces)) and ([.workspace.id] | inside($fullscreenWorkspaces) | not) or .fullscreen > 0))')

  rects=$(jq -r '.[] | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1]) \(.stableId)"' <<<"$windows")
  [ -z "$rects" ] && return 1

  args=(-f "%x,%y %wx%h|%l")
  # window mode only allows picking one of the provided boxes
  [ "$mode" = "window" ] && args+=(-r)

  freeze_start
  choice=$(printf '%s\n' "$rects" | slurp "${args[@]}")
  freeze_stop

  [ -z "$choice" ] && return 1

  # Only treat it as a window when the result exactly matches a window box.
  # A free-drag area may carry an overlapping box's label, which must be ignored.
  TARGET_GEOM="${choice%|*}"
  TARGET_WINDOW=$(jq -r --arg c "$choice" \
    '.[] | select("\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])|\(.stableId)" == $c) | .stableId' <<<"$windows")
}

handle_capture() {
  local tmp_file
  tmp_file=$(mktemp --suffix=.png)

  if grim "$@" "$tmp_file"; then
    if [ -s "$tmp_file" ]; then
      cp "$tmp_file" "$full_path"
      wl-copy <"$full_path"
      rm -f "$tmp_file"
      return 0
    fi
  fi

  rm -f "$tmp_file"
  return 1
}

case "${1,,}" in
area)
  select_target area || exit 1
  [ -z "$TARGET_GEOM" ] && exit 1
  handle_capture -g "$TARGET_GEOM"
  ;;

window)
  select_target window || exit 1
  [ -z "$TARGET_WINDOW" ] && exit 1
  handle_capture -g "$TARGET_GEOM"
  ;;

active)
  geo=$(hyprctl activewindow -j | jq -r 'if .at then "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])" else empty end')
  [ -z "$geo" ] && exit 1
  handle_capture -g "$geo"
  ;;

screen)
  focused_output=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name' | head -n 1)

  if [ -n "$focused_output" ]; then
    handle_capture -o "$focused_output"
  else
    handle_capture
  fi
  ;;

screens)
  handle_capture
  ;;

*)
  print_error
  exit 1
  ;;
esac

if [ -f "$full_path" ]; then
  editor="${SCREENSHOT_EDITOR:-swappy}"
  ACTION=$(notify-send -a "Screenshot" -i "$full_path" "Screenshot saved" "$full_path" \
    -A "view=View" -A "edit=Edit" -A "open=Open Folder" -A "delete=Delete")

  case "$ACTION" in
  view) xdg-open "$full_path" ;;
  edit) "$editor" -f "$full_path" ;;
  open) nemo --no-desktop "$full_path" || xdg-open "$save_dir" ;;
  delete) rm "$full_path" ;;
  esac
else
  exit 1
fi
