#!/bin/sh

# Use -l 2 so the second sample is accurate (first is always stale)
CPU=$(top -l 2 -n 0 -s 0 2>/dev/null | awk '/CPU usage/ {gsub(/%/, ""); cpu=int($3+$5)} END {print cpu}')
sketchybar --set "$NAME" label="${CPU:-0}%"
