import QtQuick
import QtQuick.Window
import Quickshell
import Quickshell.Io
import qs.Ui
import qs.Commons as Commons

// No imitation UI: reserve space and locate the genuine upstream Workspaces item
// running in the independent ii namespace. It receives pointer input itself.
BarWidget {
    id: root
    Component.onCompleted: console.info("Omarchical Impulse workspaces adapter runtime-split-v1")
    moduleName: "omarchical-impulse.workspaces"
    property real nativeWidth: 126
    // Reserve the original fixed-size workspace slots in the host layout.
    implicitWidth: vertical ? barSize : root.nativeWidth
    implicitHeight: vertical ? root.nativeWidth : barSize
    clip: true
    property string lastGeometry: ""
    property real lastSent: 0
    readonly property string bridge: decodeURIComponent(Qt.resolvedUrl("../bin/workspaces-ipc").toString().replace(/^file:\/\//, ""))
    function sync() {
        if (!root.QsWindow.window || heartbeat.running) return;
        const window = root.QsWindow.window;
        const screen = window.screen;
        if (!screen) return;
        // The host keeps its bar window mapped under fullscreen, but drops
        // its input. A separate overlay must explicitly follow that policy.
        if (!root.visible || root.width < 1 || window.visible === false || window.underFullscreen === true) {
            const key = "hidden:" + screen.name;
            if (lastGeometry === key && Date.now() - lastSent < 1000) return;
            lastGeometry = key;
            lastSent = Date.now();
            heartbeat.command = ["python3", bridge, "hide", screen.name];
            heartbeat.running = true;
            return;
        }

        // Wayland intentionally does not expose global QWindow coordinates.
        // Use layer anchors/margins plus the item's actual window-local point.
        const pos = root.mapToItem(window.contentItem, 0, 0);
        const windowX = window.anchors.left ? window.margins.left : screen.width - window.width - window.margins.right;
        const windowY = window.anchors.top ? window.margins.top : screen.height - window.height - window.margins.bottom;
        const args = ["python3", bridge, "geometry", screen.name,
            String(Math.round(pos.x + windowX)), String(Math.round(pos.y + windowY)),
            String(Math.round(root.width)), String(Math.round(root.height)),
            String(Math.max(1, Math.min(20, Number(setting("shown", 7))))), String(setting("showAppIcons", true) === true), String(root.vertical)];
        const key = JSON.stringify(args);
        const now = Date.now();
        if (key === lastGeometry && now - lastSent < 1000) return;
        lastGeometry = key;
        lastSent = now;
        heartbeat.command = args;
        heartbeat.running = true;
    }
    Process {
        id: heartbeat
        stdout: StdioCollector {
            onStreamFinished: {
                const result = Number(text.trim());
                if (Number.isFinite(result) && result > 0) root.nativeWidth = result;
            }
        }
    }
    // Poll cheap local geometry; IPC runs only on change or the 1s keepalive.
    Timer { interval: 50; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.sync() }
    onXChanged: Qt.callLater(sync)
    onYChanged: Qt.callLater(sync)
    onWidthChanged: Qt.callLater(sync)
    onHeightChanged: Qt.callLater(sync)
}
