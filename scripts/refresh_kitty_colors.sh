#!/usr/bin/env bash

# 1. Target the correct Caelestia ANSI sequence escape layout file
SEQ_FILE="$HOME/.local/state/caelestia/sequences.txt"

if [ ! -f "$SEQ_FILE" ]; then
    echo "Error: $SEQ_FILE does not exist yet."
    exit 1
fi

# 2. Loop through every open terminal device block (/dev/pts/*)
# owned by your active user and pipe the ANSI sequences into them
for pts_device in $(ps -U "$USER" -o tty | grep -E '^pts/' | sort -u); do
    # Direct injection updates background color layers instantly without disrupting commands
    cat "$SEQ_FILE" > "/dev/$pts_device" 2>/dev/null
done
