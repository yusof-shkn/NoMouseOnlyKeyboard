#!/usr/bin/env bash
# hypr-keyword.sh <section:option> <value>
# Drop-in replacement for "hyprctl keyword", which Hyprland 0.57 removed
# (the config is Lua now). Example:
#   hypr-keyword.sh cursor:no_hardware_cursors true
#   -> hyprctl eval 'hl.config({ cursor = { no_hardware_cursors = true } })'
key="$1"; shift
val="$*"
if [ -z "$key" ] || [ -z "$val" ]; then
    echo "usage: $(basename "$0") <section:option> <value>" >&2
    exit 1
fi

case "$val" in
    true|on|yes)   lua_val=true ;;
    false|off|no)  lua_val=false ;;
    *)
        if [[ "$val" =~ ^-?[0-9]+(\.[0-9]+)?$ ]]; then
            lua_val="$val"
        else
            esc=${val//\\/\\\\}
            esc=${esc//\"/\\\"}
            lua_val="\"$esc\""
        fi
        ;;
esac

# "decoration:blur:size" / "general:col.active_border" -> nested Lua tables
IFS=':.' read -ra parts <<< "$key"
expr="${parts[-1]} = $lua_val"
for (( i=${#parts[@]}-2; i>=0; i-- )); do
    expr="${parts[i]} = { $expr }"
done

hyprctl eval "hl.config({ $expr })"
