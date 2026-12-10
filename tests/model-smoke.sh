#!/usr/bin/env bash
# Private profile/bus; reads Hyprland state but never dispatches or changes it.
set -euo pipefail
checkout=$(realpath "${1:-$(dirname "$0")/..}")
runtime=$(realpath "${2:-$checkout/../omarchy-ii-native-control-center}")
probe=$(mktemp -d /tmp/ii-workspaces-model.XXXXXXXX)
export II_NATIVE_HOME="$probe/profile"
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
export WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-wayland-1}
export HYPRLAND_INSTANCE_SIGNATURE=${HYPRLAND_INSTANCE_SIGNATURE:-$(hyprctl instances -j | jq -r '.[0].instance')}
python3 "$runtime/bin/ii-control-center" prepare
cp -aL "$runtime/vendor/ii" "$probe/runtime"
cp "$checkout/tests/model-probe.qml" "$probe/runtime/shell.qml"
export XDG_CONFIG_HOME="$II_NATIVE_HOME/config" XDG_STATE_HOME="$II_NATIVE_HOME/state" XDG_CACHE_HOME="$II_NATIVE_HOME/cache" LANG=C.UTF-8
timeout 10s dbus-run-session -- qs --no-color -p "$probe/runtime" > "$probe/probe.log" 2>&1 || { cat "$probe/probe.log"; exit 1; }
cat "$probe/probe.log"
rg -q WORKSPACES_MODEL_PASS "$probe/probe.log"
if rg 'TypeError:|ReferenceError:|Error:|not a type|unavailable' "$probe/probe.log"; then exit 1; fi
