#!/usr/bin/env bash
set -euo pipefail

: "${XDG_VIDEOS_DIR:="$HOME/Videos"}"
SAVE_DIR="${XDG_VIDEOS_DIR}/Captures"
SCREENCAST_NAME="capture_$(date '+%F_%T_%3N').mp4"
mkdir -p "$SAVE_DIR"

STATE_FILE="/tmp/screenrecorder.state"

get_state() {
  [ -f "$STATE_FILE" ] && cat "$STATE_FILE" || echo "stopped"
}

set_state() {
  echo "$1" >"$STATE_FILE"
}

get_last_capture() {
  find "${SAVE_DIR}" -maxdepth 1 -type f -name 'capture_*.mp4' -printf '%T@ %p\n' 2>/dev/null |
    sort -nr | head -n 1 | cut -d' ' -f2-
}

is_recording() {
  pgrep -f "gpu-screen-recorder" >/dev/null
}

pause_recording() {
  if ! is_recording; then
    return 1
  fi
  pkill -SIGUSR2 -f "gpu-screen-recorder"
  set_state "paused"
  notify-send -a "Screen Recorder" -h string:x-canonical-private-synchronous:screenrecord -u critical \
    "Screen Recorder" "Recording Paused" \
    -A "resume=Resume" -A "stop=Stop" | {
      read -r action
      case "$action" in
      resume) resume_recording ;;
      stop) stop_recording ;;
      esac
    }
}

resume_recording() {
  if ! is_recording; then
    return 1
  fi
  pkill -SIGUSR2 -f "gpu-screen-recorder"
  set_state "recording"
  notify-send -a "Screen Recorder" -h string:x-canonical-private-synchronous:screenrecord \
    "Screen Recorder" "Recording Resumed" \
    -A "pause=Pause" -A "stop=Stop" | {
      read -r action
      case "$action" in
      pause) pause_recording ;;
      stop) stop_recording ;;
      esac
    }
}

stop_recording() {
  if is_recording; then
    pkill -SIGINT -f "gpu-screen-recorder"
    sleep 1
  fi
  set_state "stopped"
  local last_capture
  last_capture=$(get_last_capture)
  notify-send -a "Screen Recorder" -h string:x-canonical-private-synchronous:screenrecord \
    "Screen Recorder" "Recording Stopped" \
    -A "view=View" -A "open=Open folder" -A "delete=Delete" | {
      read -r action
      case "$action" in
      view) [ -n "$last_capture" ] && xdg-open "$last_capture" ;;
      open) xdg-open "$SAVE_DIR" ;;
      delete) [ -n "$last_capture" ] && rm -f "$last_capture" ;;
      esac
    }
}

freeze_start() {
  wayfreeze --hide-cursor &
  FREEZE_PID=$!
  sleep 0.15
}

freeze_stop() {
  if [ -n "${FREEZE_PID:-}" ]; then
    kill "$FREEZE_PID" 2>/dev/null || true
    wait "$FREEZE_PID" 2>/dev/null || true
    unset FREEZE_PID
  fi
}

umbriel_window_rects() {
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

# Interactive selection, returns a gpu-screen-recorder region: WxH+X+Y
select_region() {
  local geo rects

  rects=$(umbriel_window_rects)

  freeze_start

  case "$1" in
  area)
    if [ -n "$rects" ]; then
      geo=$(printf '%s\n' "$rects" | slurp -f "%wx%h+%x+%y" || true)
    else
      geo=$(slurp -f "%wx%h+%x+%y" || true)
    fi
    ;;
  window)
    if [ -n "$rects" ]; then
      geo=$(printf '%s\n' "$rects" | slurp -r -f "%wx%h+%x+%y" || true)
    fi
    ;;
  esac

  freeze_stop
  printf '%s' "$geo"
}

start_recording() {
  SUFFIX="${1:-screen}"
  local output_file="${SAVE_DIR}/${SCREENCAST_NAME}"
  local output region

  output=$(umbriel workspaces -j | jq -r '.[] | select(.active == true) | .output' | head -n 1)

  case "$SUFFIX" in
  area | window)
    region=$(select_region "$SUFFIX")
    if [ -z "$region" ]; then
      return 1
    fi

    gpu-screen-recorder -w region \
      -region "$region" \
      -q ultra -a default_output -k h264 -ac opus -cr full -f 144 \
      -o "$output_file" &
    ;;

  screen | *)
    if [ -z "$output" ]; then
      return 1
    fi

    gpu-screen-recorder -w "$output" \
      -q ultra -a default_output -k h264 -ac opus -cr full -f 144 \
      -o "$output_file" &
    ;;
  esac

  sleep 1
  if ! is_recording; then
    notify-send -e -a "Screen Recorder" "Failed to start recording"
    exit 1
  fi

  set_state "recording"
  notify-send -a "Screen Recorder" -h string:x-canonical-private-synchronous:screenrecord \
    "Screen Recorder" "Recording Started" \
    -A "pause=Pause" -A "stop=Stop" | {
      read -r action
      case "$action" in
      pause) pause_recording ;;
      stop) stop_recording ;;
      esac
    }
}

toggle_recording_state() {
  if ! is_recording; then
    return 1
  fi

  case "$(get_state)" in
  recording) pause_recording ;;
  paused) resume_recording ;;
  *) pause_recording ;;
  esac
}

toggle_recording() {
  local suffix="${1:-}"
  if ! is_recording; then
    case "$suffix" in
    toggle)
      start_recording screen
      ;;
    area | window | screen | "")
      start_recording "${suffix:-screen}"
      ;;
    *)
      return 1
      ;;
    esac
    return
  fi

  case "$suffix" in
  toggle) toggle_recording_state ;;
  stop | "") stop_recording ;;
  esac
}

toggle_recording "${1:-}"
