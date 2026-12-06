#!/usr/bin/env bash
# SUPER+SHIFT+P: screen tools menu (Up/Down + Enter, Esc cancels).
# While a recording runs, the same key stops it.

APP="Screen Tools"
VID_DIR="$HOME/Videos"
SLURP=(slurp -b "#00000080" -c "#3ddc84ff" -w 2)

notify() { notify-send -a "$APP" -i "$1" "$2" "$3"; }

# A recording is running: stop it (the recording below then says where it was saved).
if pgrep -x wf-recorder >/dev/null; then
    pkill -INT -x wf-recorder
    exit 0
fi

ocr="Copy Text from Screen"
qr="Scan QR Code"
color="Pick Color"
rec_sel="Record Selection"
rec_full="Record Full Screen"

choice=$(printf '%s\n' "$ocr" "$qr" "$color" "$rec_sel" "$rec_full" | rofi -dmenu -replace \
    -config ~/.config/rofi/config-screenshot.rasi \
    -i -no-show-icons -no-custom -l 5 -p "Screen tools" -selected-row 0 \
    -theme-str 'element selected.normal { background-color: @primary; text-color: @on-primary; }')
[ -z "$choice" ] && exit 0

# let the rofi window close so it is not captured
sleep 0.2

record() {
    mkdir -p "$VID_DIR"
    local file="$VID_DIR/Recording_$(date +%F_%H-%M-%S).mp4"
    local enc=()
    # Intel GPU encoding keeps the CPU free; plain software encoding otherwise.
    [ -e /usr/lib/dri/iHD_drv_video.so ] && enc=(-c h264_vaapi -d /dev/dri/renderD128)
    notify media-record "Recording started" "Press SUPER+Shift+P again to stop"
    wf-recorder "$@" "${enc[@]}" -f "$file" >/dev/null 2>&1
    if [ -s "$file" ]; then
        notify video-x-generic "Recording saved" "$file"
    else
        rm -f "$file"
        notify dialog-error "Recording failed" "Nothing was saved"
    fi
}

case "$choice" in
    "$ocr")
        region=$("${SLURP[@]}") || exit 0
        text=$(grim -g "$region" - | tesseract stdin stdout -l eng 2>/dev/null | tr -d '\f')
        if [ -n "${text//[[:space:]]/}" ]; then
            printf '%s' "$text" | wl-copy
            notify edit-copy "Text copied" "${text:0:120}"
        else
            notify dialog-information "No text found" "Try selecting a bigger area"
        fi
        ;;
    "$qr")
        tmp=$(mktemp --suffix=.png)
        grim "$tmp"
        code=$(zbarimg -q --raw "$tmp" 2>/dev/null)
        rm -f "$tmp"
        if [ -n "$code" ]; then
            printf '%s' "$code" | wl-copy
            notify edit-copy "QR code copied" "${code:0:120}"
        else
            notify dialog-information "No QR code found" "Make the code visible on screen and try again"
        fi
        ;;
    "$color")
        hex=$(hyprpicker -a -f hex 2>/dev/null)
        [ -n "$hex" ] && notify color-select "Color copied" "$hex"
        ;;
    "$rec_sel")
        region=$("${SLURP[@]}") || exit 0
        record -g "$region"
        ;;
    "$rec_full")
        record
        ;;
esac
