#!/usr/bin/env bash

OPEN_CMD="xdg-open"

search_files() {
  local query="$1"
  if command -v fd >/dev/null 2>&1; then
    fd --hidden --exclude '*/.git' --ignore-case "$query" "$HOME" |
      sed "s|$HOME|~|"
  else
    find "$HOME" \
      -not -path '*/.git/*' \
      \( -type f -o -type d \) -iname "*$query*" |
      sed "s|$HOME|~|"
  fi
}

# Add [DIR] or [FILE] prefix
prefix_type() {
  while IFS= read -r path; do
    local full_path="${path/#\~/$HOME}"
    if [ -d "$full_path" ]; then
      echo "[DIR]  $path"
    else
      echo "[FILE] $path"
    fi
  done
}

run_query() {
  local QUERY="$1"
  search_files "$QUERY" | prefix_type
}

QUERY="$(
  rofi -dmenu \
    -i \
    -mesg "Finder" \
    -config ~/.config/rofi/theme-mesg.rasi \
    -theme-str 'window {width: 500px;} listview {enabled: false;}'
)"
[ $? -ne 0 ] && exit 0
[ -z "$QUERY" ] && exit 0

while true; do
  RESULT="$(
    run_query "$QUERY" 2>/dev/null | rofi -dmenu \
      -i \
      -mesg "Finder" \
      -config ~/.config/rofi/theme-mesg.rasi \
      -theme-str 'window {width: 1000px;} listview {columns: 1; lines: 12;}'
  )"
  [ $? -ne 0 ] && exit 0
  [ -z "$RESULT" ] && exit 0

  # Handle "!! newsearch"
  if [[ "$RESULT" == "!! "* ]]; then
    QUERY="${RESULT#!! }"
    continue # rerun loop with new query
  fi

  RESULT="${RESULT#\[DIR\] }"
  RESULT="${RESULT#\[FILE\] }"
  RESULT="$(echo "$RESULT" | sed -E 's/^[[:space:]]+//; s|^~|'"$HOME"'|')"

  if [ -d "$RESULT" ]; then
    xdg-open "$RESULT" >/dev/null 2>&1 &
  else
    "$OPEN_CMD" "$RESULT" >/dev/null 2>&1 &
  fi
  exit 0
done
