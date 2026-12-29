#!/bin/bash

# The proofing box's temperature, from the app server that launchd runs on the
# Mac with the Shimmer docked (repo shimmer-proofing). Ask that server, never
# the dock itself: only one program can read the dock.
URL=http://localhost:8081/temperature.json
AGENT="$HOME/Library/LaunchAgents/local.proofing-box.server.plist"

# A decimal point for printf, also in a locale with a decimal comma.
export LC_ALL=C

# Nord
NORD4=0xffd8dee9
NORD9=0xff81a1c1
NORD11=0xffbf616a
NORD12=0xffd08770

# Tinted style: the item's accent at 20% alpha behind text in the full accent,
# instead of a solid accent fill with dark text. tint 0xffRRGGBB -> 0x33RRGGBB
tint() { echo "0x33${1:4}"; }

# This config is on every Mac, the thermometer on one. Hide it elsewhere.
if [ ! -e "$AGENT" ]; then
    sketchybar --set "$NAME" drawing=off
    exit 0
fi

# "<state> <celsius>". The server gives null for celsius when the last reading
# is over a minute old. No answer at all leaves STATE empty.
read -r STATE CELSIUS < <(curl -sf --max-time 3 "$URL" | jq -r '
    . as $all | .sensors[] | select(.id == "box")
    | if .fault then "fault"
      elif .celsius == null then "stale"
      elif .celsius < $all.low then "cold \(.celsius)"
      elif .celsius > $all.high then "warm \(.celsius)"
      else "right \(.celsius)" end' 2>/dev/null)

# Material Design thermometer glyphs (nf-md-thermometer*): plain, low, high,
# alert and off.
case "$STATE" in
    right) ICON="󰔏"; COLOR=$NORD12 ;;
    cold)  ICON="󱃃"; COLOR=$NORD9 ;;
    warm)  ICON="󱃂"; COLOR=$NORD11 ;;
    fault) ICON="󰸁"; COLOR=$NORD11 ;;
    *)     ICON="󱔱"; COLOR=$NORD4 ;;
esac

# No current reading: grey dashes, never the last number, which would pass for
# a live one. The same heavier grey wash as a muted volume.
if [ -n "$CELSIUS" ]; then
    LABEL="$(printf '%.1f' "$CELSIUS")°"
    BG=$(tint "$COLOR")
elif [ "$STATE" = fault ]; then
    LABEL="Fault"
    BG=$(tint "$COLOR")
else
    LABEL="--"
    BG=0x664c566a
fi

sketchybar --set "$NAME" \
    drawing=on \
    icon="$ICON" \
    label="$LABEL" \
    icon.color="$COLOR" \
    label.color="$COLOR" \
    background.color="$BG"
