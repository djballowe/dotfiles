#!/usr/bin/env bash
set -e

readonly BIG_PICTURE_TITLE="Steam Big Picture Mode"

# Preserve the original mode when existing Sunshine entries omit a profile.
if (( $# > 1 )); then
    echo "Usage: $0 [ipad|iphone|living_room]" >&2
    exit 1
fi
readonly STREAM_PROFILE="${1-ipad}"

# Fixed screen profiles: mode and desktop scale. Client settings cannot override them.
case "$STREAM_PROFILE" in
    ipad)
        STREAM_MODE="2560x1600@120"
        STREAM_SCALE=1
        ;;
    iphone)
        STREAM_MODE="2560x1440@120"
        STREAM_SCALE=1
        ;;
    living_room)
        # Raise FPS only after confirming the Moonlight client's capabilities.
        STREAM_MODE="3840x2160@60"
        STREAM_SCALE=1
        ;;
    *)
        echo "Unknown stream profile: $STREAM_PROFILE (expected ipad, iphone, or living_room)" >&2
        exit 1
        ;;
esac
readonly STREAM_MODE STREAM_SCALE

big_picture_is_open() {
    hyprctl clients | grep -Fq "title: $BIG_PICTURE_TITLE"
}

# Create the virtual Sunshine display
if ! hyprctl monitors | grep -q "Monitor STREAM"; then
    hyprctl output create headless STREAM
    sleep 0.5
fi

# Reuse the same output for every named Sunshine entry, one session at a time.
echo "Configuring STREAM for ${STREAM_PROFILE}: ${STREAM_MODE}, scale ${STREAM_SCALE}"
hyprctl eval \
    "hl.monitor({ output = \"STREAM\", mode = \"${STREAM_MODE}\", position = \"3840x0\", scale = ${STREAM_SCALE} })"

# workspace 9
hyprctl eval \
    'hl.workspace_rule({ workspace = "9", monitor = "STREAM", default = true, persistent = true })'

# workspace 9 on STREAM
hyprctl dispatch \
    'hl.dsp.workspace.move({ workspace = "9", monitor = "STREAM" })'

# Open Steam Big Picture and move its window to the streaming workspace
setsid -f steam steam://open/bigpicture

for _ in {1..50}; do
    if big_picture_is_open; then
        hyprctl dispatch \
            "hl.dsp.window.move({ workspace = \"9\", follow = false, window = \"title:^($BIG_PICTURE_TITLE)$\" })"
        hyprctl dispatch \
            'hl.dsp.focus({ workspace = "9" })'
        exit 0
    fi

    sleep 0.2
done

echo "Timed out waiting for $BIG_PICTURE_TITLE" >&2
exit 1
