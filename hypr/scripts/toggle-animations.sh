#!/usr/bin/env bash
cache_file="$HOME/.cache/toggle_animation"
if [[ $(cat $HOME/.config/hypr/conf/animation.conf) == *"disabled"* ]]; then
    echo ":: Toggle blocked by disabled.conf variation."
else
    if [ -f $cache_file ]; then
        ~/.config/hypr/scripts/hypr-keyword.sh animations:enabled true
        rm $cache_file
    else
        ~/.config/hypr/scripts/hypr-keyword.sh animations:enabled false
        touch $cache_file
    fi
fi
