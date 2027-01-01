#!/bin/sh

set -eu

DIR="$(dirname "$0")"
RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp}"
PRIMARY="$(xrandr --query | awk '/ primary / {print $1; exit}')"
[ -n "$PRIMARY" ] || PRIMARY="$(xrandr --query | awk '/ connected / {print $1; exit}')"

for pid in $(pgrep -u "$(id -u)" -x polybar || true); do
    kill "$pid"
done
while pgrep -u "$(id -u)" -x polybar >/dev/null; do sleep 0.2; done

for monitor in $(xrandr --query | awk '/ connected / {print $1}'); do
    config="$DIR/config.ini"
    if [ "$monitor" != "$PRIMARY" ]; then
        config="$RUNTIME_DIR/polybar-config-$monitor.ini"
        sed 's/modules-right = volume wired wifi battery date tray/modules-right = volume wired wifi battery date/' \
            "$DIR/config.ini" > "$config"
    fi
    MONITOR="$monitor" polybar -c "$config" main >/tmp/polybar-$monitor.log 2>&1 &
done
