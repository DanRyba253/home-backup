#/bin/bash
CAPS_PIPE="/tmp/capslang_caps_pipe"
LANG_PIPE="/tmp/capslang_lang_pipe"
[[ -p $CAPS_PIPE ]] || mkfifo $CAPS_PIPE
[[ -p $LANG_PIPE ]] || mkfifo $LANG_PIPE

cleanup() {
    rm -f "$CAPS_PIPE";
    rm -f "$LANG_PIPE";
    kill $(jobs -p) 2>/dev/null;
}
trap cleanup EXIT

evtest /dev/input/event3 |
    grep --line-buffered LED_CAPSL |
    awk '{print $NF; fflush()}' |
    sed -u 's/^0$/CAPS_OFF/; s/^1$/CAPS_ON/' > $CAPS_PIPE &

niri msg event-stream |
    grep --line-buffered "Keyboard layout switched:" |
    awk '{print $NF; fflush()}' |
    sed -u 's/^0$/en/; s/^1$/ru/' > $LANG_PIPE &

CUR_CAPS=$(cat /sys/class/leds/input*::capslock/brightness | sed "s/^0$/CAPS_OFF/; s/^1$/CAPS_ON/")
CUR_LANG=$(niri msg --json keyboard-layouts | jq -r '.current_idx' | sed "s/^0$/en/; s/^1$/ru/")

tail -fq $CAPS_PIPE $LANG_PIPE | while read -r line; do
    if [[ $line == "en" || $line == "ru" ]]; then
        CUR_LANG=$line
    else
        CUR_CAPS=$line
    fi
    if [[ $CUR_CAPS == "CAPS_OFF" ]]; then
        echo {\"text\": \"$CUR_LANG\"}
    else
        echo {\"text\": \"${CUR_LANG^^}\"}
    fi
done


