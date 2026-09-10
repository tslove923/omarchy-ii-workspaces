import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Hyprland
import qs.Commons
import qs.Ui

// Workspace indicator styled after illogical-impulse's Workspaces.qml: a
// fixed row of slots, an animated pill sliding under the focused workspace,
// occupied workspaces drawn as a translucent capsule that joins with its
// occupied neighbors instead of showing as separate rounded rectangles, and
// (when a workspace is occupied) the focused window's app icon overlaid on
// its slot -- the same "biggest window's icon" idea ii's Workspaces.qml uses.
BarWidget {
  id: root
  moduleName: "trevor.ii-workspaces"

  readonly property int shown: Math.max(1, Math.round(Number(setting("shown", 10))))
  readonly property bool showAppIcons: setting("showAppIcons", true) === true
  readonly property real slotSize: root.vertical ? root.barSize : Style.space(20)
  readonly property real pillMargin: 2
  readonly property real iconSize: root.slotSize * 0.62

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

  // The biggest (by screen area) toplevel on a workspace, mirroring ii's
  // HyprlandData.biggestWindowForWorkspace -- the icon shown for a slot with
  // several windows is the one most likely to be "what you'd recognize".
  function biggestWindowClass(id) {
    var workspace = workspaceById(id)
    if (!workspace) return ""
    var values = workspace.toplevels.values
    var bestClass = ""
    var bestArea = -1
    for (var i = 0; i < values.length; i++) {
      var ipc = values[i].lastIpcObject || {}
      var size = ipc.size || [0, 0]
      var area = (Number(size[0]) || 0) * (Number(size[1]) || 0)
      if (area > bestArea) {
        bestArea = area
        bestClass = String(ipc.class || "")
      }
    }
    return bestClass
  }

  // Chromium webapp windows (omarchy-launch-webapp) get a class chromium
  // derives from the app URL itself (e.g.
  // "chrome-lidarr.int.4loves.us__-Default"), not the app's real
  // desktop-entry id ("Lidarr") -- so byId()/heuristicLookup() never match
  // them (confirmed: heuristicLookup("chrome-lidarr.int.4loves.us__-Default")
  // returns null). Recover the app by finding the omarchy-launch-webapp
  // desktop entry whose URL host appears in the class string.
  function webappEntryForClass(klass) {
    if (klass.indexOf("chrome-") !== 0) return null
    var lower = klass.toLowerCase()
    var apps = DesktopEntries.applications ? DesktopEntries.applications.values : []
    for (var i = 0; i < apps.length; i++) {
      var exec = apps[i].execString || ""
      var match = exec.match(/omarchy-launch-webapp\s+"?([^"\s]+)"?/)
      if (!match) continue
      var host = match[1].replace(/^[a-zA-Z][a-zA-Z0-9+.-]*:\/\//, "").split(/[\/:?#]/)[0].toLowerCase()
      if (host && lower.indexOf(host) !== -1) return apps[i]
    }
    return null
  }

  // Best-effort desktop-entry / themed-icon lookup for a window class, the
  // same fallback chain AppLibrary.iconSource follows for the rest of the
  // bar (desktop entry -> themed icon name -> generic executable icon),
  // plus the webapp and heuristic fallbacks above for windows byId() alone
  // can't match.
  function iconSourceForClass(klass) {
    if (!klass) return ""
    var entry = DesktopEntries.byId ? DesktopEntries.byId(klass) : null
    if (!entry) entry = webappEntryForClass(klass)
    if (!entry && DesktopEntries.heuristicLookup) entry = DesktopEntries.heuristicLookup(klass)
    if (entry && entry.icon) return Quickshell.iconPath(entry.icon, true)
    var themed = Quickshell.iconPath(klass, true)
    if (themed.length > 0) return themed
    return Quickshell.iconPath("application-x-executable", true)
  }

  readonly property int focusedId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
  // Recomputed whenever workspace membership or focus changes so the
  // occupied capsule, active pill, and icons all stay in sync with Hyprland.
  property var occupiedStates: computeOccupiedStates()
  property var iconSources: computeIconSources()

  function computeOccupiedStates() {
    var states = []
    for (var i = 0; i < root.shown; i++) states.push(occupied(i + 1))
    return states
  }

  function computeIconSources() {
    var sources = []
    for (var i = 0; i < root.shown; i++) sources.push(iconSourceForClass(biggestWindowClass(i + 1)))
    return sources
  }

  function refreshStates() {
    occupiedStates = computeOccupiedStates()
    iconSources = computeIconSources()
  }

  Connections {
    target: Hyprland.workspaces
    function onValuesChanged() { root.refreshStates() }
  }
  Connections {
    target: Hyprland
    function onFocusedWorkspaceChanged() { root.refreshStates() }
    function onRawEvent(event) { root.refreshStates() }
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
        width: root.slotSize
        height: root.slotSize
        radius: root.slotSize / 2
        topLeftRadius: leftJoined ? 0 : radius
        bottomLeftRadius: leftJoined ? 0 : radius
        topRightRadius: rightJoined ? 0 : radius
        bottomRightRadius: rightJoined ? 0 : radius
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
    width: root.slotSize - root.pillMargin * 2
    height: root.slotSize - root.pillMargin * 2

    Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
  }

  // ---- App icons: one per occupied slot, behind the number/click layer so
  //      a click still lands on the WidgetButton above it.
  Item {
    anchors.fill: parent
    visible: root.showAppIcons

    Repeater {
      model: root.shown

      IconImage {
        required property int index
        readonly property bool hasIcon: root.occupiedStates[index] === true && root.iconSources[index] !== ""

        x: root.vertical ? (root.slotSize - implicitSize) / 2 : index * root.slotSize + (root.slotSize - implicitSize) / 2
        y: root.vertical ? index * root.slotSize + (root.slotSize - implicitSize) / 2 : (root.slotSize - implicitSize) / 2
        implicitSize: root.iconSize
        source: hasIcon ? root.iconSources[index] : ""
        opacity: hasIcon ? (root.focusedId === index + 1 ? 0 : 0.55) : 0

        Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
      }
    }
  }

  // ---- Clickable slots + numbers, on top of the pill and icon layers.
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
        // The number recedes once an icon takes over an occupied, unfocused
        // slot -- focused always shows the number so the pill stays legible.
        text: workspaceId === 10 ? "0" : String(workspaceId)
        opacity: (root.showAppIcons && isOccupied && !isFocused) ? 0 : 1
        useActiveColor: false
        foreground: isFocused ? (root.bar ? root.bar.background : Color.background)
          : (isOccupied ? (root.bar ? root.bar.barForeground : Color.foreground) : Color.muted)
        fixedWidth: root.slotSize
        fixedHeight: root.slotSize
        onPressed: function() { root.focusWorkspace(workspaceId) }

        Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
      }
    }
  }
}
