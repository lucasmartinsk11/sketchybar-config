#!/bin/sh

FOCUSED="${FOCUSED_WORKSPACE}"

if [ -z "$FOCUSED" ]; then
  FOCUSED=$(aerospace list-workspaces --focused 2>/dev/null)
fi

if [ -n "$FOCUSED" ]; then
  sketchybar --set "$NAME" label="$FOCUSED"
fi
