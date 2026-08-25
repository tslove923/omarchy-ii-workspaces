# ii Workspaces (Omarchy bar-widget)

Workspace indicator for the Omarchy shell bar, styled after the
[illogical-impulse](https://github.com/end-4/dots-hyprland) Quickshell config's
`Workspaces.qml`: an animated pill slides under the focused workspace, and
occupied workspaces are drawn as a translucent capsule that joins with its
occupied neighbors instead of showing as separate rounded boxes. Numbers stay
in the bar's own font (no Nerd Font glyphs), so it matches the rest of an
Omarchy bar rather than importing ii's typography.

## Install

```sh
omarchy plugin add https://github.com/tslove923/omarchy-ii-workspaces --enable
omarchy-shell shell rescanPlugins
omarchy bar move trevor.ii-workspaces --section left
```

## Settings

| key     | default | meaning                        |
|---------|---------|---------------------------------|
| `shown` | 10      | number of fixed workspace slots |
