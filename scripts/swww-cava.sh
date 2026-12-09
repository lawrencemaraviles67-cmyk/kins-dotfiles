#!/bin/bash

# 1. Set your preferred colors manually (No parsing tool required)
COLOR1="#ff79c6"  # Primary color
COLOR2="#bd93f9"  # Secondary color
COLOR3="#8be9fd"  # Accent color

# 2. Overwrite CAVA configuration using cat
mkdir -p /home/kin/.config/cava
cat << EOF > /home/kin/.config/cava/config
[general]
framerate = 60

[color]
gradient = 1
gradient_count = 3
gradient_color_1 = '$COLOR1'
gradient_color_2 = '$COLOR2'
gradient_color_3 = '$COLOR3'
EOF

# 3. Apply colors to Kitty terminal slots
if [ -n "$KITTY_WINDOW_ID" ] || pgrep kitty > /dev/null; then
    kitty @ set-colors "color1=$COLOR1" "color2=$COLOR2" "color3=$COLOR3" 2>/dev/null
fi

# 4. Refresh CAVA session instantly
pkill -USR2 cava 2>/dev/null || true
