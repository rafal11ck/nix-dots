#!/usr/bin/env bash

if [ "$1" = "--inner" ]; then
    until ip -o addr | grep -q "inet .*scope global"; do sleep 0.1; done
    exec env HOME="$2" FLATPAK_USER_DIR="$REAL_HOME/.local/share/flatpak" flatpak run org.vinegarhq.Sober
fi

if [ -z "$1" ]; then
    echo "usage: sober-profile.sh <name>" >&2
    exit 1
fi

home="$HOME/.local/share/sober-profiles/$1"
app="$home/.var/app/org.vinegarhq.Sober"
main="$HOME/.var/app/org.vinegarhq.Sober"
if [ ! -d "$app/data/sober/packages" ]; then
    mkdir -p "$app/data/sober" "$app/config"
    cp -a --reflink=auto "$main/data/sober/packages" "$app/data/sober/"
    cp -a --reflink=auto "$main/config/sober" "$app/config/"
fi

export REAL_HOME=$HOME
unshare --user --map-current-user --net -- "$0" --inner "$home" &
pid=$!
sleep 0.2
pasta --quiet --config-net -t none -u none -T none -U none "$pid"
wait "$pid"
