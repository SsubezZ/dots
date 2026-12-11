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
    ./screenshot.sh <action>
    ...valid actions are...
        area     : snip selected area
        window   : snip selected window (with scratchpad support)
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

window_rects() {
  local scratch_count active_ws

  scratch_count=$(umbriel windows -j | jq '[.[] | select(.scratchpad != "" and .visible == true)] | length')

  if [ "$scratch_count" -gt 0 ]; then
    umbriel windows -j | jq -r '.[] | select(.scratchpad != "" and .visible == true) | "\(.x),\(.y) \(.w)x\(.h)"'
  else
    active_ws=$(umbriel workspaces -j | jq -r '[.[] | select(.active == true) | .id]')

    umbriel windows -j | jq -r --argjson ws "$active_ws" '
      .[] | select(.scratchpad == "" and .visible == true and (.workspace as $w | ($ws | index($w)) != null))
      | "\(.x),\(.y) \(.w)x\(.h)"'
  fi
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
  rects=$(window_rects)

  freeze_start
  if [ -n "$rects" ]; then
    geo=$(printf '%s\n' "$rects" | slurp)
  else
    geo=$(slurp)
  fi
  freeze_stop

  [ -z "$geo" ] && exit 1
  handle_capture -g "$geo"
  ;;

window)
  rects=$(window_rects)
  [ -z "$rects" ] && exit 1

  freeze_start
  geo=$(printf '%s\n' "$rects" | slurp -r)
  freeze_stop

  [ -z "$geo" ] && exit 1
  handle_capture -g "$geo"
  ;;

active)
  geo=$(umbriel windows -j | jq -r '.[] | select(.active == true) | "\(.x),\(.y) \(.w)x\(.h)"')
  [ -z "$geo" ] && exit 1
  handle_capture -g "$geo"
  ;;

screen)
  focused_output=$(umbriel workspaces -j | jq -r '.[] | select(.active == true) | .output' | head -n 1)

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
