#!/bin/sh

MODE="$AEROSPACE_MODE"

case "$MODE" in
  "service")
    sketchybar --set "$NAME" label="SVC" \
                             label.color=0xffdca561 \
                             drawing=on
    ;;
  "apps")
    sketchybar --set "$NAME" label="APPS" \
                             label.color=0xff98bb6c \
                             drawing=on
    ;;
  *)
    sketchybar --set "$NAME" label="" drawing=off
    ;;
esac
