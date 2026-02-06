#!/bin/sh

GPU=$(ioreg -r -d 1 -c AGXAccelerator 2>/dev/null \
  | grep -o '"Device Utilization %"=[0-9]*' \
  | awk -F= '{print $2}' \
  | head -1)

if [ -z "$GPU" ]; then
  GPU=$(ioreg -r -d 1 -c IOAccelerator 2>/dev/null \
    | grep -o '"Device Utilization %"=[0-9]*' \
    | awk -F= '{print $2}' \
    | head -1)
fi

sketchybar --set "$NAME" label="${GPU:-0}%"
