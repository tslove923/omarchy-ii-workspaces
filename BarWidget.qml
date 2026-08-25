import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import qs.Commons
import qs.Ui

// Workspace indicator styled after illogical-impulse's Workspaces.qml: a
// fixed row of slots, an animated pill sliding under the focused workspace,
// and occupied workspaces drawn as a translucent capsule that joins with its
// occupied neighbors instead of showing as separate rounded rectangles.
BarWidget {
  id: root
  moduleName: "trevor.ii-workspaces"

  readonly property int shown: Math.max(1, Math.round(Number(setting("shown", 10))))
  readonly property real slotSize: root.vertical ? root.barSize : Style.space(20)
  readonly property real slotGap: 0
  readonly property real pillMargin: 2

  function workspaceById(id) {
    var values = Hyprland.workspaces.values
    for (var i = 0; i < values.length; i++) {
      if (values[i].id === id) return values[i]
    }
    return null
  }

  function occupied(id) {
    var workspace = workspaceById(id)
    return workspace !== null && workspace.toplevels.values.length > 0
  }

  readonly property int focusedId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
  // Recomputed whenever workspace membership or focus changes so the
  // occupied capsule and active pill both stay in sync with Hyprland.
  property var occupiedStates: computeOccupiedStates()

  function computeOccupiedStates() {
    var states = []
    for (var i = 0; i < root.shown; i++) states.push(occupied(i + 1))
    return states
  }

  function refreshStates() { occupiedStates = computeOccupiedStates() }

  Connections {
    target: Hyprland.workspaces
    function onValuesChanged() { root.refreshStates() }
  }
  Connections {
    target: Hyprland
    function onFocusedWorkspaceChanged() { root.refreshStates() }
  }

  function focusWorkspace(id) {
    if (!root.bar) return
    root.bar.run("hyprctl dispatch " + Util.shellQuote("hl.dsp.focus({ workspace = \"" + id + "\" })"))
  }

  implicitWidth: root.vertical ? slotSize : slotSize * root.shown
  implicitHeight: root.vertical ? slotSize * root.shown : slotSize

  // ---- Occupied capsule: one rounded rect per slot, radius on the side
  //      facing an unoccupied neighbor only, so adjacent occupied slots melt
  //      into a single pill instead of showing a seam.
  Item {
    id: occupiedLayer
    anchors.fill: parent

    Repeater {
      model: root.shown

      Rectangle {
        required property int index

        readonly property bool isOccupied: root.occupiedStates[index] === true
        readonly property bool leftJoined: index > 0 && root.occupiedStates[index - 1] === true
        readonly property bool rightJoined: index < root.shown - 1 && root.occupiedStates[index + 1] === true

        x: root.vertical ? 0 : index * root.slotSize
        y: root.vertical ? index * root.slotSize : 0
        width: root.vertical ? root.slotSize : root.slotSize
        height: root.vertical ? root.slotSize : root.slotSize
        radius: root.slotSize / 2
        topLeftRadius: (root.vertical ? leftJoined : leftJoined) ? 0 : radius
        bottomLeftRadius: (root.vertical ? rightJoined : leftJoined) ? 0 : radius
        topRightRadius: (root.vertical ? leftJoined : rightJoined) ? 0 : radius
        bottomRightRadius: (root.vertical ? rightJoined : rightJoined) ? 0 : radius
        color: Color.foreground
        opacity: isOccupied ? 0.12 : 0

        Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        Behavior on topLeftRadius { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        Behavior on bottomLeftRadius { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        Behavior on topRightRadius { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        Behavior on bottomRightRadius { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
      }
    }
  }

  // ---- Active workspace pill: slides to the focused slot.
  Rectangle {
    id: activePill
    radius: width < height ? width / 2 : height / 2
    color: root.bar ? root.bar.urgent : Color.urgent

    readonly property int activeIndex: Math.max(0, Math.min(root.shown - 1, root.focusedId - 1))

    x: root.vertical ? root.pillMargin : activeIndex * root.slotSize + root.pillMargin
    y: root.vertical ? activeIndex * root.slotSize + root.pillMargin : root.pillMargin
    width: root.vertical ? root.slotSize - root.pillMargin * 2 : root.slotSize - root.pillMargin * 2
    height: root.vertical ? root.slotSize - root.pillMargin * 2 : root.slotSize - root.pillMargin * 2

    Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
  }

  // ---- Clickable slots + numbers, on top of the pill layers.
  GridLayout {
    anchors.fill: parent
    columns: root.vertical ? 1 : root.shown
    rows: root.vertical ? root.shown : 1
    columnSpacing: 0
    rowSpacing: 0

    Repeater {
      model: root.shown

      WidgetButton {
        required property int index
        readonly property int workspaceId: index + 1
        readonly property bool isFocused: root.focusedId === workspaceId
        readonly property bool isOccupied: root.occupiedStates[index] === true

        bar: root.bar
        text: workspaceId === 10 ? "0" : String(workspaceId)
        useActiveColor: false
        foreground: isFocused ? (root.bar ? root.bar.background : Color.background)
          : (isOccupied ? (root.bar ? root.bar.barForeground : Color.foreground) : Color.muted)
        fixedWidth: root.slotSize
        fixedHeight: root.slotSize
        onPressed: function() { root.focusWorkspace(workspaceId) }
      }
    }
  }
}
