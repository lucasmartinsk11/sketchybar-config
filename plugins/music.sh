#!/bin/sh

next() {
  osascript -e 'tell application "Music" to play next track'
}

back() {
  osascript -e 'tell application "Music" to play previous track'
}

play() {
  osascript -e 'tell application "Music" to playpause'
}

repeat() {
  REPEAT=$(osascript -e 'tell application "Music" to get song repeat' 2>/dev/null)
  case "$REPEAT" in
    *off*)
      osascript -e 'tell application "Music" to set song repeat to all'
      sketchybar -m --set music.repeat icon.highlight=on
      ;;
    *)
      osascript -e 'tell application "Music" to set song repeat to off'
      sketchybar -m --set music.repeat icon.highlight=off
      ;;
  esac
}

shuffle() {
  SHUFFLE=$(osascript -e 'tell application "Music" to get shuffle enabled' 2>/dev/null)
  if [ "$SHUFFLE" = "false" ]; then
    osascript -e 'tell application "Music" to set shuffle enabled to true'
    sketchybar -m --set music.shuffle icon.highlight=on
  else
    osascript -e 'tell application "Music" to set shuffle enabled to false'
    sketchybar -m --set music.shuffle icon.highlight=off
  fi
}

update() {
  RUNNING=$(osascript -e 'application "Music" is running' 2>/dev/null)

  if [ "$RUNNING" != "true" ]; then
    sketchybar -m --set music.name drawing=off popup.drawing=off
    return
  fi

  STATE=$(osascript -e 'tell application "Music" to get player state' 2>/dev/null)

  TRACK=""
  ARTIST=""

  if echo "$STATE" | grep -qi "playing"; then
    TRACK=$(osascript -e 'tell application "Music" to get name of current track' 2>/dev/null | cut -c1-15)
    ARTIST=$(osascript -e 'tell application "Music" to get artist of current track' 2>/dev/null | cut -c1-10)
  elif echo "$STATE" | grep -qi "paused"; then
    TRACK=$(osascript -e 'tell application "Music" to get name of current track' 2>/dev/null | cut -c1-15)
    ARTIST=$(osascript -e 'tell application "Music" to get artist of current track' 2>/dev/null | cut -c1-10)
  fi

  args=()

  if [ -n "$TRACK" ]; then
    if [ -n "$ARTIST" ]; then
      args+=(--set music.name label="${TRACK} - ${ARTIST}" drawing=on)
    else
      args+=(--set music.name label="${TRACK}" drawing=on)
    fi
  else
    args+=(--set music.name label="Not Playing" drawing=on)
  fi

  if echo "$STATE" | grep -qi "playing"; then
    args+=(--set music.play icon=󰏤)
  else
    args+=(--set music.play icon=󰐊)
  fi

  SHUFFLE=$(osascript -e 'tell application "Music" to get shuffle enabled' 2>/dev/null)
  REPEAT=$(osascript -e 'tell application "Music" to get song repeat' 2>/dev/null)

  if [ "$SHUFFLE" = "true" ]; then
    args+=(--set music.shuffle icon.highlight=on)
  else
    args+=(--set music.shuffle icon.highlight=off)
  fi

  if echo "$REPEAT" | grep -qi "off"; then
    args+=(--set music.repeat icon.highlight=off)
  else
    args+=(--set music.repeat icon.highlight=on)
  fi

  sketchybar -m "${args[@]}"
}

mouse_clicked() {
  case "$NAME" in
    "music.next") next ;;
    "music.back") back ;;
    "music.play") play ;;
    "music.shuffle") shuffle ;;
    "music.repeat") repeat ;;
    *) return ;;
  esac
}

case "$SENDER" in
  "mouse.clicked") mouse_clicked ;;
  "mouse.exited.global"|"front_app_switched") sketchybar --set music.name popup.drawing=off ;;
  "forced") exit 0 ;;
  *) update ;;
esac
