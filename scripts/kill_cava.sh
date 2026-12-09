#!/usr/bin/env bash

# 1. Grab the active cava process ID
CAVA_PID=$(pgrep -x cava)

if [ -z "$CAVA_PID" ]; then
    echo "No running instances of cava found."
    exit 0
fi

# 2. Extract the terminal parent's process ID
PARENT_TERMINAL_PID=$(ps -o ppid= -p "$CAVA_PID" | xargs)

# 3. Get the exact binary name of your terminal emulator
TERMINAL_BIN=$(ps -o comm= -p "$PARENT_TERMINAL_PID" | xargs)

# 4. Terminate the old window session
kill -9 "$PARENT_TERMINAL_PID" 2>/dev/null

# 5. Relaunch the terminal using its specific command flag
case "$TERMINAL_BIN" in
    kitty)
        kitty --detach cava
        ;;
    alacritty)
        alacritty -e cava &
        ;;
    foot)
        foot -e cava &
        ;;
    wezterm)
        wezterm start -- cava &
        ;;
    *)
        # Generic fallback flag for standard X11/Wayland terminals
        "$TERMINAL_BIN" -e cava &
        ;;
esac

exit 0
