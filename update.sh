#!/usr/bin/env bash

cd "$PROJECTS/compiled-dotfiles" || exit 1

CONFIG="$HOME/.config"

declare -a con=(
    "qutebrowser"
    )

for i in "${con[@]}"
do
    echo "Copying $i"
    rsync -aL --chmod=D+w,F+w "$CONFIG/$i" "./.config"
done
