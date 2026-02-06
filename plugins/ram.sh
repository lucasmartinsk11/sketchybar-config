#!/bin/sh

FREE_PCT=$(memory_pressure 2>/dev/null | awk '/System-wide memory free percentage:/ {gsub(/%/, "", $NF); print $NF}')

if [ -n "$FREE_PCT" ]; then
  USED=$((100 - FREE_PCT))
  sketchybar --set "$NAME" label="${USED}%"
else
  sketchybar --set "$NAME" label="N/A"
fi
