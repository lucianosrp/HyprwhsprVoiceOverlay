import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import qs.Common
import qs.Widgets
import qs.Modules.Plugins
import qs.DCommon.Widgets
import "styles"

DesktopPluginComponent {
    id: root

    minWidth: 180
    minHeight: 70

    // ── Settings shared by every style ───────────────────────────────
    function num(key, def, lo, hi) {
        var v = Number(pluginData[key] ?? def)
        if (!isFinite(v))
            v = def
        return Math.max(lo, Math.min(hi, v))
    }

    // "equalizer" (mirrored bars) or "astral" (stardust over a planet horizon)
    readonly property string style: pluginData.style === "astral" ? "astral" : "equalizer"
    // What to show when hyprwhspr is NOT recording:
    //   "dim"    – faint placeholder so the widget stays visible and resizable
    //              without having to start dictation
    //   "hidden" – fully transparent (pure overlay; only appears while recording)
    readonly property string idleBehavior: pluginData.idleBehavior ?? "dim"
    readonly property real idleOpacity: num("idleOpacity", 40, 10, 100) / 100
    readonly property real activeOpacity: num("activeOpacity", 100, 10, 100) / 100
    readonly property bool showIcon: pluginData.showIcon ?? true
    readonly property bool showBackground: pluginData.showBackground ?? false
    readonly property string appearance: pluginData.appearance ?? "auto"
    readonly property bool lightMode: appearance === "light" || (appearance === "auto" && SessionData.isLightMode)

    readonly property var visual: styleLoader.item
    readonly property bool active: root.visual ? root.visual.active : false
    readonly property real smooth: root.visual ? root.visual.smooth : 0
    readonly property color accent: root.visual ? root.visual.accent : Theme.primary
    readonly property bool idleVisible: !root.active && root.idleBehavior === "dim"

    // ── Size from settings sliders ───────────────────────────────────
    // Desktop-widget size is stored per-monitor. Current DMS keeps it in
    // SessionData.desktopWidgetInstancePositions; older releases kept it in the
    // instance's "positions" and updated it through SettingsData. The
    // Width/Height sliders write widthPx/heightPx into the instance config and
    // are mirrored into the saved size, so they resize the widget live.
    readonly property int cfgWidth: Math.round(pluginData.widthPx ?? 0)
    readonly property int cfgHeight: Math.round(pluginData.heightPx ?? 0)
    readonly property bool sessionPositions: typeof SessionData.updateDesktopWidgetInstancePosition === "function"

    onCfgWidthChanged: if (root.cfgWidth > 0) sizeApplyTimer.restart()
    onCfgHeightChanged: if (root.cfgHeight > 0) sizeApplyTimer.restart()

    Timer {
        id: sizeApplyTimer
        interval: 120
        onTriggered: root.applyConfiguredSize()
    }

    function storedPositions() {
        if (root.sessionPositions)
            return (SessionData.desktopWidgetInstancePositions || {})[root.instanceId] || {}
        return (root.instanceData && root.instanceData.positions) ? root.instanceData.positions : {}
    }

    function applyConfiguredSize() {
        if (!root.instanceId || root.cfgWidth <= 0 || root.cfgHeight <= 0)
            return
        var positions = root.storedPositions()
        var keys = Object.keys(positions).filter(k => k.charAt(0) !== "_")
        if (keys.length === 0)
            keys = [""]
        for (var i = 0; i < keys.length; i++) {
            var cur = positions[keys[i]] || {}
            if (cur.width === root.cfgWidth && cur.height === root.cfgHeight)
                continue
            var update = {
                "width": root.cfgWidth,
                "height": root.cfgHeight
            }
            if (root.sessionPositions)
                SessionData.updateDesktopWidgetInstancePosition(root.instanceId, keys[i], update)
            else
                SettingsData.updateDesktopWidgetInstancePosition(root.instanceId, keys[i], update)
        }
    }

    // On first run, seed the sliders from the widget's actual current size so
    // they reflect reality instead of snapping to an arbitrary default.
    function initSizeFromCurrent() {
        if (!root.instanceId || (pluginData.widthPx ?? 0) > 0)
            return
        var positions = root.storedPositions()
        var w = 0, h = 0
        for (var k in positions) {
            if (k.charAt(0) !== "_" && positions[k] && positions[k].width) {
                w = positions[k].width
                h = positions[k].height
                break
            }
        }
        if (!w) {
            w = Math.round(root.width) || 380
            h = Math.round(root.height) || 130
        }
        SettingsData.updateDesktopWidgetInstanceConfig(root.instanceId, {
            "widthPx": Math.round(w),
            "heightPx": Math.round(h)
        })
    }

    Component.onCompleted: {
        Qt.callLater(root.initSizeFromCurrent)
        root.rewatchRuntime()
    }

    // ── hyprwhspr state ──────────────────────────────────────────────
    // hyprwhspr creates recording_status (and writes audio_level every 100 ms)
    // in $XDG_RUNTIME_DIR/hyprwhspr only while recording. Directory watchers
    // (inotify) report it appearing and disappearing, so nothing polls while
    // idle; audio_level is read in-process, and only while recording. Older
    // hyprwhspr releases used ~/.config/hyprwhspr, which is watched as well
    // (the compatibility symlinks it holds dangle while idle and aren't listed).
    readonly property string runtimeBase: Quickshell.env("XDG_RUNTIME_DIR") || ""
    readonly property string runtimeDir: runtimeBase ? runtimeBase + "/hyprwhspr" : ""
    readonly property string legacyDir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/hyprwhspr"

    readonly property bool runtimeRecording: runtimeStatus.count > 0
    readonly property bool legacyRecording: legacyStatus.count > 0
    readonly property bool recording: runtimeRecording || legacyRecording
    property real level: 0.0

    onRecordingChanged: if (!root.recording) root.level = 0

    FolderListModel {
        id: runtimeStatus
        nameFilters: ["recording_status"]
        showDirs: false
        showHidden: true
    }

    // A directory watcher misses files if its directory is created (or
    // recreated by a hyprwhspr restart) after it started, so re-arm it
    // whenever the hyprwhspr directory appears or disappears.
    FolderListModel {
        folder: root.runtimeBase ? "file://" + root.runtimeBase : ""
        nameFilters: ["hyprwhspr"]
        showFiles: false
        showDirs: true
        showHidden: true
        onCountChanged: root.rewatchRuntime()
    }

    function rewatchRuntime() {
        runtimeStatus.folder = ""
        if (root.runtimeDir)
            Qt.callLater(() => runtimeStatus.folder = "file://" + root.runtimeDir)
    }

    FolderListModel {
        id: legacyStatus
        folder: "file://" + root.legacyDir
        nameFilters: ["recording_status"]
        showDirs: false
        showHidden: true
    }

    FileView {
        id: levelFile
        path: root.recording ? (root.runtimeRecording ? root.runtimeDir : root.legacyDir) + "/audio_level" : ""
        blockLoading: true
        printErrors: false
    }

    Timer {
        interval: 60
        repeat: true
        running: root.recording
        onTriggered: {
            levelFile.reload()
            var v = parseFloat(levelFile.text())
            root.level = isNaN(v) ? 0 : Math.max(0, Math.min(1, v))
        }
    }

    // ── Visuals ──────────────────────────────────────────────────────
    opacity: root.active ? root.activeOpacity : (root.idleBehavior === "hidden" ? 0 : root.idleOpacity)
    Behavior on opacity {
        NumberAnimation { duration: 200; easing.type: Easing.InOutQuad }
    }

    // Backing panel: shown when the user enabled it, OR as an outline hint in
    // the idle "dim" state so the resizable bounds are visible.
    Rectangle {
        anchors.fill: parent
        radius: Theme.cornerRadius
        visible: root.showBackground || root.idleVisible
        color: root.showBackground ? Theme.withAlpha(Theme.surfaceContainer, 0.55)
                                    : Theme.withAlpha(Theme.surfaceContainer, 0.22)
        border.width: 1
        border.color: root.showBackground
            ? Theme.withAlpha(Theme.outline, 0.25)
            : Theme.withAlpha(root.accent, 0.35)
    }

    Loader {
        id: styleLoader
        anchors.fill: parent
        sourceComponent: root.style === "astral" ? astralStyle : equalizerStyle
    }

    Component {
        id: equalizerStyle
        EqualizerStyle {
            pluginData: root.pluginData
            recording: root.recording
            level: root.level
            idleDim: root.idleBehavior === "dim"
        }
    }

    Component {
        id: astralStyle
        AstralStyle {
            pluginData: root.pluginData
            recording: root.recording
            level: root.level
            idleDim: root.idleBehavior === "dim"
            lightMode: root.lightMode
            maxFps: root.num("maxFps", 60, 15, 240)
        }
    }

    // Soft pulsing mic glyph in the corner while recording.
    Item {
        visible: root.showIcon
        width: 26
        height: 26
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 6

        Rectangle {
            anchors.centerIn: parent
            width: 20 + 14 * root.smooth
            height: width
            radius: width / 2
            color: root.accent
            opacity: 0.16 * root.smooth
        }
        Rectangle {
            anchors.centerIn: parent
            width: 22 + 6 * root.smooth
            height: width
            radius: width / 2
            color: "transparent"
            border.width: 1
            border.color: Theme.withAlpha(root.accent, root.active ? 0.55 : 0.25)
        }
        DIcon {
            anchors.centerIn: parent
            name: root.active ? "mic" : "mic_off"
            size: 15
            color: root.active ? root.accent : Theme.withAlpha(root.accent, 0.7)
        }
    }
}
