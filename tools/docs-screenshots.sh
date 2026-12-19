#!/bin/sh
# Takes the user guide's screenshots (tools/scenarios/docs-shots.qml) and
# writes them to docs/src/images/guide/<language>/.
#
#   tools/docs-screenshots.sh <extracted AppImage folder> [en|fr]
#
# The window is shown at 1280×800 on a virtual display (Xvfb), and each
# picture is taken from that display with ImageMagick's import, menus and
# dialogs included. A signalling server and a second computer, "studio-b",
# publishing a video and an audio stream, are simulated on this one for the
# telepresence steps: the server is gst-webrtc-signalling-server, from PATH,
# and studio-b runs on the package's own GStreamer.
set -eu

APPDIR="$(cd "${1:?usage: $0 <extracted AppImage folder> [en|fr]}" && pwd)"
LANG_CODE="${2:-en}"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$REPO/docs/src/images/guide/$LANG_CODE"
PORT="${SIGNALLER_PORT:-8443}"
GST="$APPDIR/usr/lib/gstreamer"
WORK="$(mktemp -d)"
mkdir -p "$OUT" "$WORK/home" "$WORK/config/scenic-native"
# a user who chose the language in Settings: the first scene is named in it
printf '{"language": "%s"}\n' "$LANG_CODE" > "$WORK/config/scenic-native/scenic.json"

pids=""
cleanup() {
    # shellcheck disable=SC2086 # a list of process ids
    kill $pids 2> /dev/null || true
    rm -rf "$WORK"
}
trap cleanup EXIT

gst-webrtc-signalling-server --host 127.0.0.1 --port "$PORT" > "$WORK/server.log" 2>&1 &
pids="$pids $!"
sleep 1

# studio-b, the remote computer, publishing as Scenic does: streams video0 and
# audio0, with its peer name
streams=0
studio_b() {
    streams=$((streams + 1))
    env GST_PLUGIN_SYSTEM_PATH_1_0="$GST/lib/gstreamer-1.0" \
        GST_PLUGIN_SCANNER_1_0="$GST/libexec/gstreamer-1.0/gst-plugin-scanner" \
        GST_REGISTRY_1_0="$WORK/registry.bin" GIO_MODULE_DIR="$GST/lib/gio/modules" \
        "$GST/bin/gst-launch-1.0" "$@" > "$WORK/studio-b-$streams.log" 2>&1 &
    pids="$pids $!"
}
studio_b videotestsrc is-live=true pattern=pinwheel \
    ! video/x-raw,width=1280,height=720,framerate=30/1 \
    ! textoverlay text=studio-b font-desc="Sans Bold 120" valignment=center halignment=center \
      shaded-background=true \
    ! videoconvert \
    ! webrtcsink signaller::uri="ws://127.0.0.1:$PORT" \
      meta="meta,name=video0,peer_name=studio-b,media_type=video"
studio_b audiotestsrc is-live=true wave=sine freq=330 volume=0.2 \
    ! webrtcsink signaller::uri="ws://127.0.0.1:$PORT" \
      meta="meta,name=audio0,peer_name=studio-b,media_type=audio"
sleep 3

# The screen is larger than the window: the video windows the guide opens
# are moved off to its right, out of the pictures.
DISPLAY_NUM="${DOCS_DISPLAY:-:97}"
Xvfb "$DISPLAY_NUM" -screen 0 2600x1000x24 -nolisten tcp > "$WORK/xvfb.log" 2>&1 &
pids="$pids $!"
sleep 1
export DISPLAY="$DISPLAY_NUM"

# The scenario writes one request to .request ("click x y", "move x y" or
# "shot name") and waits for the file to go.
rm -f "$OUT/.request"
# Every other window (the Video Monitor's) out of the way, first
clear_view() {
    main="$(xdotool search --name '^Scenic' | head -n 1)"
    for w in $(xdotool search --onlyvisible --name '.*'); do
        if [ "$w" != "$main" ]; then
            xdotool windowmove "$w" 1300 0 2> /dev/null || true
        fi
    done
    sleep 0.2
}
serve() {
    while true; do
        if [ -f "$OUT/.request" ]; then
            read -r verb a b < "$OUT/.request" || true
            clear_view
            case "$verb" in
            click) xdotool mousemove "$a" "$b" click 1 ;;
            move)  xdotool mousemove "$a" "$b" ;;
            shot)
                sleep 0.1
                import -window root -crop 1280x800+0+0 +repage "$OUT/$a.png" ;;
            esac
            rm -f "$OUT/.request"
        fi
        sleep 0.1
    done
}
serve &
pids="$pids $!"

# The package's launcher, drawing with OpenGL: Vulkan cannot present on Xvfb
sed 's/QSG_RHI_BACKEND=vulkan/QSG_RHI_BACKEND=opengl/' "$APPDIR/AppRun" > "$WORK/AppRun"
chmod +x "$WORK/AppRun"

# Nothing of this computer's session: no Wayland, no portals (D-Bus), no
# PipeWire, so that no picture can show its screen or devices.
env -u WAYLAND_DISPLAY -u DBUS_SESSION_BUS_ADDRESS -u XDG_RUNTIME_DIR \
    -u XDG_SESSION_TYPE -u PIPEWIRE_REMOTE \
    HOME="$WORK/home" XDG_CONFIG_HOME="$WORK/config" APPDIR="$APPDIR" \
    SCORE_AUDIO_BACKEND=dummy \
    SCENIC_SCENARIO="$REPO/tools/scenarios/docs-shots.qml" \
    SCENIC_SHOT_DIR="$OUT" SCENIC_DOCS_LANG="$LANG_CODE" \
    SCENIC_DOCS_SIGNALLER="ws://127.0.0.1:$PORT" \
    timeout 180 "$WORK/AppRun" -platform xcb --no-restore \
    > "$WORK/app.log" 2>&1 || true

grep "\[docs\]" "$WORK/app.log" | sort -u || true
if ! grep -q "\[docs\] DONE" "$WORK/app.log"; then
    tail -20 "$WORK/app.log"
    exit 1
fi

# Numbered callouts, which the guide's steps refer to: "x y" per number, in
# order. Numbers only, so that the pictures need no translation.
FONT="$REPO/qml/Scenic/assets/fonts/Inter-Bold.ttf"
callouts() {
    file="$OUT/$1.png"
    n=1
    shift
    while [ $# -ge 2 ]; do
        magick "$file" \
            -fill '#e5303a' -stroke white -strokewidth 2 \
            -draw "circle $1,$2 $(($1 + 13)),$2" \
            -fill white -stroke none -font "$FONT" -pointsize 15 \
            -annotate "+$(($1 - 4))+$(($2 + 5))" "$n" \
            "$file"
        n=$((n + 1))
        shift 2
    done
}
#        pages     + menus   scenes   undo      Peers     Session   matrix    status
callouts main-window \
         170 158   470 20    350 56   1040 20   1178 58   1241 58   740 380   680 760
#        source    destination  connection
callouts first-connection \
         290 214   505 90       548 176
#        connect   publish   subscribe
callouts peers-panel \
         205 76    232 148   305 226
