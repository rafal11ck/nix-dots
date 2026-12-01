#!/usr/bin/env bash
#
# Toggles the tablet as a second monitor streamed by Sunshine to Moonlight.

msg() {
    echo "$2"
    notify-send -u "$1" "Tablet" "$2"
}

if systemctl --user is-active -q sunshine; then
    systemctl --user stop sunshine
    hyprctl output remove TABLET >/dev/null
    msg normal "Tablet display disabled"
else
    if ! hyprctl output create headless TABLET | grep -q ok; then
        msg critical "Failed to create the TABLET output"
        exit 1
    fi
    echo "TABLET output created, starting Sunshine..."
    systemctl --user start --no-block sunshine
    (
        for _ in $(seq 20); do
            if ss -Hltn sport = :47989 | grep -q .; then
                msg normal "Tablet display ready, connect with Moonlight to $(ip -4 route get 1.1.1.1 | grep -oP 'src \K\S+')"
                exit
            fi
            sleep 0.5
        done
        msg critical "Sunshine did not start, check journalctl --user -u sunshine"
    ) &
    disown
fi
