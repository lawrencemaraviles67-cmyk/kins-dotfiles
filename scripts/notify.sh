#!/bin/bash

# Path to your MP3 file
SOUND_FILE="$HOME/Pictures/104.mp3"

if [ ! -f "$SOUND_FILE" ]; then
    echo "Error: MP3 file not found at $SOUND_FILE"
    exit 1
fi

# Monitor D-Bus and trigger only on the specific interface line
dbus-monitor "interface='org.freedesktop.Notifications',member='Notify'" | \
while read -r line; do
    if echo "$line" | grep -q "interface=org.freedesktop.Notifications"; then
        # Play in background so it doesn't delay the next check
        mpg123 -q "$SOUND_FILE" & 
    fi
done
