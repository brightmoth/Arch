#!/bin/sh
pkill -u "$(id -u)" -x polybar
while pgrep -u "$(id -u)" -x polybar >/dev/null; do sleep 0.2; done
polybar main >/tmp/polybar.log 2>&1 &
