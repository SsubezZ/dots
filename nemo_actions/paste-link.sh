#!/bin/bash

# Get the clipboard content (multiple paths separated by newlines)
LINK_PATHS=$(wl-paste -t text/plain)

# Destination directory
DEST_DIR="$1"

# Ensure destination directory is provided
if [ -z "$DEST_DIR" ]; then
	exit 1 # Exit if no destination is provided
fi

# Process each path from the clipboard
echo "$LINK_PATHS" | while read -r LINK_PATH; do
	# Check if the path exists (file or directory)
	if [ -e "$LINK_PATH" ]; then # Check if it exists (file or directory)
		LINK_NAME="$(basename "${LINK_PATH}")"
		ln -s "$LINK_PATH" "$DEST_DIR/$LINK_NAME"
	fi
done
