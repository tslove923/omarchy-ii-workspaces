# Omarchical Impulse — Workspaces

The Illogical Impulse workspace indicator in the Omarchy bar, backed by
Omarchy's monitor-local workspace layout.

Plugin ID: `omarchical-impulse.workspaces`.

## What it does

- Shows the current workspace and occupied workspaces using the original
  indicator, occupancy masks, icon layers, and animations.
- Supports workspace switching and accumulated scroll-wheel navigation.
- Resolves application icons, retaining workspace numbers when an icon is absent.
- Handles Omarchy's ten-workspace monitor blocks, including active workspaces
  beyond the configured visible range and visiting workspaces.

The default visible count is seven, with application icons enabled. The compact
presentation uses 18 px workspace slots.

## How it works

Omarchy reserves the widget's bar space and reports its output, position, and
settings to the shared
[Omarchical Impulse Runtime](https://github.com/tslove923/omarchical-impulse-runtime).
The original Illogical Impulse `Workspaces.qml` draws the widget in a small native
surface. A narrow adapter supplies Hyprland workspace state and dispatches
workspace actions using Omarchy's monitor conventions.

No second ii process is started, no desktop is replaced, and no keybindings are
changed. The runtime's source patches and pinned hashes document the integration.

## Install

Install **Omarchical Impulse Runtime** first; Control Center is not needed. Your
notification daemon remains unchanged. Clone this plugin into a permanent checkout:

```sh
git clone https://github.com/tslove923/omarchy-ii-workspaces.git
cd omarchy-ii-workspaces
./bin/install
```

The installer enables **Omarchical Impulse Workspaces**. Reposition it in Omarchy's bar settings. Remove any other
workspace widget from that slot if you do not want two indicators. Inline
settings `shown` and `showAppIcons` control the visible count and application
icons. Removing this widget from the bar hides its native surface; the shared
shared runtime can continue serving other components.

Installation preserves an existing widget's section, position, and inline settings,
or adds a center slot. It restarts Omarchy and verifies a fresh host engine and
matching runtime build. Run `./bin/install` again after pulling updates; a rescan
alone can retain stale QML. `./bin/uninstall` removes only this element while
leaving the runtime and other elements available.

## Source and development

The original workspace presentation, documented compatibility patch, and source
provenance live in the shared runtime. This repository contains the
Omarchy host adapter and its tests.

```sh
bash tests/model-smoke.sh "$PWD" /path/to/omarchical-impulse-runtime
bash tests/wrapper-smoke.sh "$PWD"
```

Model tests use synthetic workspaces and do not switch real workspaces or move
windows. Multi-monitor hotplug, physical clicks, dragging, and Super-key reveal
still need coverage. The upstream right-click overview is not enabled, because
its full overview component is not started alongside Omarchy. This is development
software, with no tagged stable release.
