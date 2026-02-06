#!/bin/sh

update() {
  if ! docker info >/dev/null 2>&1; then
    sketchybar --set "$NAME" drawing=off
    return
  fi

  IMAGES=$(docker images --format '{{.Repository}}:{{.Tag}}' 2>/dev/null | grep -v '<none>' | wc -l | tr -d ' ')

  if [ "$IMAGES" -gt 0 ] 2>/dev/null; then
    sketchybar --set "$NAME" label="$IMAGES" drawing=on
  else
    sketchybar --set "$NAME" label="0" drawing=on
  fi
}

mouse_clicked() {
  if ! docker info >/dev/null 2>&1; then
    return
  fi

  POPUP_STATE=$(sketchybar --query "$NAME" | jq -r '.popup.drawing')

  if [ "$POPUP_STATE" = "on" ]; then
    sketchybar --set "$NAME" popup.drawing=off
    return
  fi

  sketchybar --remove '/docker\.img\..*/' 2>/dev/null

  IMAGES=$(docker images --format '{{.Repository}}:{{.Tag}}' 2>/dev/null | grep -v '<none>')

  if [ -z "$IMAGES" ]; then
    sketchybar --add item docker.img.none popup."$NAME" \
               --set docker.img.none label="No images" \
                                     label.color=0xffffffff \
                                     icon.drawing=off \
                                     background.drawing=off
  else
    INDEX=0
    while IFS= read -r img; do
      [ -z "$img" ] && continue
      SHORT=$(echo "$img" | cut -c1-30)
      sketchybar --add item "docker.img.$INDEX" popup."$NAME" \
                 --set "docker.img.$INDEX" label="$SHORT" \
                                           label.color=0xffffffff \
                                           icon.drawing=off \
                                           background.drawing=off
      INDEX=$((INDEX + 1))
    done <<< "$IMAGES"

    sketchybar --add item docker.img.pull popup."$NAME" \
               --set docker.img.pull label="Pull All" \
                                     label.color=0xff7fb4ca \
                                     icon=󰁪 \
                                     icon.color=0xff7fb4ca \
                                     background.drawing=off \
                                     click_script="osascript -e 'tell application \"Terminal\" to do script \"docker images --format \\\"{{.Repository}}:{{.Tag}}\\\" | grep -v \\\"<none>\\\" | xargs -I{} docker pull {}\"'; sketchybar --set docker popup.drawing=off"
  fi

  sketchybar --set "$NAME" popup.drawing=on
}

case "$SENDER" in
  "mouse.clicked") mouse_clicked ;;
  "mouse.exited.global"|"front_app_switched") sketchybar --set "$NAME" popup.drawing=off ;;
  *) update ;;
esac
