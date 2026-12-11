#!/bin/bash

# Check if at least one file or directory is selected
if [ "$#" -eq 0 ]; then
	exit 1 # Exit if no files or directories are selected
fi

# Copy all selected paths to clipboard (separated by newlines)
for ITEM in "$@"; do
	echo "$ITEM"
done | wl-copy
