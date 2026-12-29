#!/usr/bin/env bash
# appkill: list running apps and kill the ones you pick.
#   appkill.sh      apps with a window (needs xprop, X11)
#   appkill.sh -a   every process you own, including background/tray apps

# Never offer these: killing them can end your session or break audio
PROTECTED='^(systemd|\(sd-pam\)|Xorg|X|xinit|startx|i3|i3bar|dbus-daemon|dbus-broker|dbus-broker-lau|pipewire|pipewire-pulse|wireplumber)$'

# This script and everything above it (your shell, your terminal)
ancestors=" "
p=$$
while [[ -n $p && $p -gt 1 ]]; do
    ancestors+="$p "
    p=$(ps -o ppid= -p "$p" | tr -d ' ')
done

window_names() {
    local id pid
    for id in $(xprop -root _NET_CLIENT_LIST 2>/dev/null | grep -o '0x[0-9a-f]*'); do
        pid=$(xprop -id "$id" _NET_WM_PID 2>/dev/null | awk '/=/ {print $3}')
        [[ -n $pid ]] && ps -o comm= -p "$pid"
    done | sort -u
}

pids_of() {
    ps -u "$UID" -o pid=,comm= |
        awk -v n="$1" '{pid=$1; sub(/^ *[0-9]+ +/, ""); if ($0 == n) print pid}'
}

# Name the terminal window so i3 can float it
[[ -t 1 ]] && printf '\033]0;appkill\007'

mode=windows
[[ $1 == -a ]] && mode=all
if [[ $mode == windows ]] && ! command -v xprop >/dev/null; then
    echo "xprop not found (sudo pacman -S xorg-xprop), showing all processes."
    mode=all
fi

while true; do
    if [[ $mode == all ]]; then
        mapfile -t names < <(ps -u "$UID" -o comm= | sort -u)
    else
        mapfile -t names < <(window_names)
    fi

    apps=()
    printf '\n %3s  %-18s %5s %9s\n' "#" APP PROCS MEMORY
    for name in "${names[@]}"; do
        [[ $name =~ $PROTECTED ]] && continue
        pids=$(pids_of "$name" | paste -sd,)
        [[ -z $pids ]] && continue
        read -r count mem < <(ps -o rss= -p "$pids" |
            awk '{s+=$1; c++} END {printf "%d %.0f", c, s/1024}')
        (( mem > 0 )) || continue     # skips kernel threads and dead processes
        apps+=("$name")
        printf ' %3d  %-18s %5s %6s MB\n' "${#apps[@]}" "$name" "$count" "$mem"
    done

    echo
    read -rp "Numbers to kill (e.g. 1 3), r = refresh, q = quit: " -a choice || break
    [[ ${choice[0]} == q ]] && break

    for n in "${choice[@]}"; do
        [[ $n =~ ^[1-9][0-9]*$ ]] && (( n <= ${#apps[@]} )) || continue
        name=${apps[n-1]}
        targets=()
        own=0
        for pid in $(pids_of "$name"); do
            if [[ $ancestors == *" $pid "* ]]; then own=1; else targets+=("$pid"); fi
        done
        (( own )) && echo "Keeping the $name that this script is running in."
        (( ${#targets[@]} )) || continue

        read -rp "Kill $name (${#targets[@]} processes)? Unsaved work is lost. [y/N] " ok
        [[ $ok == [yY] ]] || continue

        kill "${targets[@]}" 2>/dev/null          # ask nicely first
        sleep 2
        kill -9 "${targets[@]}" 2>/dev/null       # force whatever is left
        sleep 0.5
        if [[ -n $(ps -o stat= -p "$(IFS=,; echo "${targets[*]}")" | grep -v '^Z') ]]; then
            echo "Some $name processes are still running."
        else
            echo "$name killed."
        fi
    done
done
