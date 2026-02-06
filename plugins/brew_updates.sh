#!/bin/sh

update() {
  COUNT=$(brew outdated 2>/dev/null | wc -l | tr -d ' ')

  if [ "$COUNT" -gt 0 ] 2>/dev/null; then
    sketchybar --set "$NAME" label="$COUNT" drawing=on
  else
    sketchybar --set "$NAME" label="0" drawing=on
  fi
}

mouse_clicked() {
  POPUP_STATE=$(sketchybar --query "$NAME" | jq -r '.popup.drawing')

  if [ "$POPUP_STATE" = "on" ]; then
    sketchybar --set "$NAME" popup.drawing=off
    return
  fi

  sketchybar --remove '/brew\.pkg\..*/' 2>/dev/null

  OUTDATED=$(brew outdated 2>/dev/null)

  if [ -z "$OUTDATED" ]; then
    sketchybar --add item brew.pkg.none popup."$NAME" \
               --set brew.pkg.none label="All up to date" \
                                   label.color=0xffffffff \
                                   icon.drawing=off \
                                   background.drawing=off
  else
    INDEX=0
    while IFS= read -r pkg; do
      [ -z "$pkg" ] && continue
      sketchybar --add item "brew.pkg.$INDEX" popup."$NAME" \
                 --set "brew.pkg.$INDEX" label="$pkg" \
                                         label.color=0xffffffff \
                                         icon.drawing=off \
                                         background.drawing=off
      INDEX=$((INDEX + 1))
    done <<< "$OUTDATED"

    sketchybar --add item brew.pkg.update popup."$NAME" \
               --set brew.pkg.update label="Update All" \
                                     label.color=0xff98bb6c \
                                     icon=󰁪 \
                                     icon.color=0xff98bb6c \
                                     background.drawing=off \
                                     click_script="osascript -e 'tell application \"Terminal\" to do script \"brew upgrade\"'; sketchybar --set brew popup.drawing=off"
  fi

  sketchybar --set "$NAME" popup.drawing=on
}

case "$SENDER" in
  "mouse.clicked") mouse_clicked ;;
  "mouse.exited.global"|"front_app_switched") sketchybar --set "$NAME" popup.drawing=off ;;
  *) update ;;
esac
