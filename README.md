# ii Native Workspaces

This is the current native implementation on `main` of
[omarchy-ii-workspaces](https://github.com/tslove923/omarchy-ii-workspaces).
The previous implementation is preserved on
[`deprecated`](https://github.com/tslove923/omarchy-ii-workspaces/tree/deprecated).
The plugin ID is now `trevor.ii-native-workspaces`. This is development source,
not a tagged stable release.

Original Illogical Impulse workspace presentation, not a lookalike. The fixed-size Omarchy slot sends geometry/settings to the existing native ii runtime. Its original Workspaces.qml still owns occupancy masks, trailing indicator, hover overlays, icon masking and transitions, vertical layout and special-workspace presentation.

The documented minimal patch substitutes an Omarchy monitor-local model and dispatcher, connects settings, and retains numbers for missing app icons. Workspace slots use Omarchy's ten-workspace monitor blocks (not seven-workspace groups); active workspace slots expand when necessary and visiting active workspaces are represented rather than falsely highlighted. Wheel deltas accumulate before dispatch.

## Dependencies

Requires `trevor.ii-native-control-center` with its `nativeWorkspacesBridge` module. No additional ii process or daemon is started. The source patch and pinned hashes live in that runtime's `provenance/` directory. Upstream license: GPL-3.0-only.

## Coverage and boundaries

Isolated original QML loading and actual Hyprland occupancy/focus were verified. Model fixtures cover workspace14, workspace20, visiting active workspace, and missing icon fallback. Multi-monitor hotplug, physical clicks and Super-key reveal remain unverified. The original right-click overview flag remains present, but the full ii overview is deliberately not started alongside Omarchy; it is not currently a functional entry point. No keybindings are changed.

Installation replaces only the old workspace widget ID in the existing layout; all inline settings and positions are preserved. Old plugin and shell.json are backed up for recovery. Restore the old widget ID incrementally to roll back without overwriting newer bar edits.

## Install / migrate

Install the current [Control Center `main`](https://github.com/tslove923/omarchy-ii-control-center)
first; it already includes the native workspace bridge and pinned source patches.
Clone this adapter directly into its new plugin directory (do not overwrite an
existing directory):

```sh
git clone --branch main https://github.com/tslove923/omarchy-ii-workspaces.git \
  ~/.config/omarchy/plugins/trevor.ii-native-workspaces
omarchy-shell shell rescanPlugins
```

In Omarchy's bar settings, enable **ii Native Workspaces** in the desired slot and
remove the old **ii Workspaces** widget. Keep the old plugin installed for
rollback. For an existing hand-edited layout, back up `shell.json`, replace only
widget ID `trevor.ii-workspaces` with `trevor.ii-native-workspaces`, and retain its
section, position and inline settings. No automated migration installer is
provided by this repository. Restore only that widget ID to roll back.

For source checks, pass the Control Center checkout explicitly when it is not
in the historical sibling directory used by test defaults:

```sh
bash tests/model-smoke.sh "$PWD" /path/to/omarchy-ii-control-center
bash tests/wrapper-smoke.sh "$PWD"
```
