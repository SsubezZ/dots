#!/bin/bash

# Set the selected image as wallpaper using swaybg
if [ "$#" -ne 1 ]; then
  exit 1
fi

IMG="$1"

if [ ! -f "$IMG" ]; then
  exit 1
fi

# Replace any running swaybg instance
pkill -x swaybg 2>/dev/null

# Start swaybg in the background
swaybg -i "$IMG" -m fill >/dev/null 2>&1 &
disown
