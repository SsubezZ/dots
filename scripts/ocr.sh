#!/usr/bin/env bash

tmp_file=$(mktemp --suffix=.png)
trap 'rm -f "$tmp_file"; [ -n "$FREEZE_PID" ] && kill "$FREEZE_PID" 2>/dev/null' EXIT

wayfreeze --hide-cursor &
FREEZE_PID=$!
sleep 0.15

geo=$(slurp)

kill "$FREEZE_PID" 2>/dev/null
wait "$FREEZE_PID" 2>/dev/null
FREEZE_PID=""

[[ -z "$geo" ]] && exit 1

if ! grim -g "$geo" "$tmp_file"; then
  notify-send -a "OCR" "OCR Failed" "Screenshot capture failed"
  exit 1
fi

ocr_text=$(tesseract "$tmp_file" stdout -l eng 2>/dev/null)

if [[ -n "$ocr_text" ]]; then
  text_length=${#ocr_text}
  short_text=${ocr_text:0:150}

  if ((text_length > 150)); then
    short_text="${short_text} ......"
  fi

  echo -n "$ocr_text" | wl-copy

  notify-send -a "OCR" "OCR Success(Text Copied)" "\n$short_text"
else
  notify-send -a "OCR" "OCR Failed" "No text recognized or operation failed"
fi
