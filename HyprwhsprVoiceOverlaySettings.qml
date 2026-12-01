import QtQuick
import qs.Common
import qs.Widgets
import qs.Modules.Plugins
import qs.DCommon.Widgets

PluginSettings {
    id: root
    pluginId: "hyprwhsprVoiceOverlay"

    readonly property bool astral: styleSetting.value === "astral"

    // Collapsible sections. Which ones are open is remembered in the plugin's
    // state; only "Layout & visibility" starts open.
    property var openSections: ({"layout": true})

    function isOpen(section) {
        return root.openSections[section] === true
    }

    function toggleSection(section) {
        var next = Object.assign({}, root.openSections)
        next[section] = !root.isOpen(section)
        root.openSections = next
        root.saveState("openSections", next)
    }

    onPluginServiceChanged: if (pluginService) root.openSections = root.loadState("openSections", root.openSections)

    component SectionHeader: Item {
        id: header
        property string text
        property string section
        readonly property bool open: root.isOpen(section)

        width: parent.width
        height: headerRow.height + Theme.spacingM

        Row {
            id: headerRow
            anchors.bottom: parent.bottom
            spacing: Theme.spacingXS

            DIcon {
                anchors.verticalCenter: parent.verticalCenter
                name: header.open ? "expand_more" : "chevron_right"
                size: Theme.iconSizeSmall
                color: Theme.primary
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: header.text
                font.pixelSize: Theme.fontSizeMedium
                font.weight: Font.DemiBold
                color: Theme.primary
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggleSection(header.section)
        }
    }

    StyledText {
        width: parent.width
        text: "Hyprwhspr Voice Overlay"
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.surfaceText
    }

    StyledText {
        width: parent.width
        text: "A voice visualizer for the desktop and overview that appears only while hyprwhspr is recording. Place and resize it from the desktop-widget controls; enable 'Show on overview' to see it over the overview."
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
        wrapMode: Text.WordWrap
    }

    SelectionSetting {
        id: styleSetting
        settingKey: "style"
        label: "Style"
        description: "Equalizer is a row of mirrored bars. Astral is a ribbon of stardust over a planet horizon, with drifting motes and fleeting constellations. The settings below change with the style."
        options: [
            {label: "Equalizer", value: "equalizer"},
            {label: "Astral", value: "astral"}
        ]
        defaultValue: "equalizer"
    }

    // ── Layout & visibility ──────────────────────────────────────────
    SectionHeader { text: "Layout & visibility"; section: "layout" }

    SliderSetting {
        visible: root.isOpen("layout")
        settingKey: "widthPx"
        label: "Width"
        description: "Widget width in pixels. Resizes the widget live (alternative to dragging the corner)."
        minimum: 180
        maximum: 2400
        defaultValue: 380
        unit: "px"
    }

    SliderSetting {
        visible: root.isOpen("layout")
        settingKey: "heightPx"
        label: "Height"
        minimum: 70
        maximum: 1000
        defaultValue: 130
        unit: "px"
    }

    SelectionSetting {
        visible: root.isOpen("layout")
        settingKey: "idleBehavior"
        label: "When not recording"
        description: "The dim placeholder keeps the widget faintly visible so you can move and resize it without dictating. Hidden makes it appear only while recording."
        options: [
            {label: "Show dim placeholder", value: "dim"},
            {label: "Hidden (overlay only)", value: "hidden"}
        ]
        defaultValue: "dim"
    }

    SelectionSetting {
        visible: root.astral && root.isOpen("layout")
        settingKey: "exitStyle"
        label: "Exit animation"
        description: "What happens when recording stops. The widget is gone as soon as the animation ends."
        options: [
            {label: "Dissolve (stardust disperses)", value: "dissolve"},
            {label: "Collapse (folds into a point)", value: "collapse"},
            {label: "Fade", value: "fade"},
            {label: "None (disappear instantly)", value: "none"}
        ]
        defaultValue: "dissolve"
    }

    SliderSetting {
        visible: root.isOpen("layout")
        settingKey: "exitDuration"
        label: "Exit duration"
        description: "How long the visualizer takes to disappear after recording stops."
        minimum: 0
        maximum: 2000
        defaultValue: 450
        unit: "ms"
    }

    SliderSetting {
        visible: root.isOpen("layout")
        settingKey: "activeOpacity"
        label: "Active opacity"
        description: "Overall opacity while recording."
        minimum: 10
        maximum: 100
        defaultValue: 100
        unit: "%"
    }

    SliderSetting {
        visible: root.isOpen("layout")
        settingKey: "idleOpacity"
        label: "Idle opacity"
        description: "How visible the dim placeholder is when not recording."
        minimum: 10
        maximum: 100
        defaultValue: 40
        unit: "%"
    }

    ToggleSetting {
        visible: root.isOpen("layout")
        settingKey: "showIcon"
        label: "Show mic glyph"
        description: "Pulsing microphone icon in the corner."
        defaultValue: true
    }

    ToggleSetting {
        visible: root.isOpen("layout")
        settingKey: "showBackground"
        label: "Show background panel"
        description: "Translucent rounded panel behind the visualizer for busy wallpapers."
        defaultValue: false
    }

    // ── Response ─────────────────────────────────────────────────────
    SectionHeader { text: "Response"; section: "response" }

    SliderSetting {
        visible: root.isOpen("response")
        settingKey: "sensitivity"
        label: "Sensitivity"
        description: "Gain applied to the mic level. 150–200% suits most mics."
        minimum: 50
        maximum: 500
        defaultValue: 200
        unit: "%"
    }

    SliderSetting {
        visible: root.isOpen("response")
        settingKey: "autoGain"
        label: "Auto gain"
        description: "Adapts to your recent loudness so normal speech uses the full range on any mic. 0% uses Sensitivity alone."
        minimum: 0
        maximum: 100
        defaultValue: 70
        unit: "%"
    }

    SliderSetting {
        visible: root.isOpen("response")
        settingKey: "motionSpeed"
        label: "Motion speed"
        description: "How fast the bars shimmer or the ribbon undulates."
        minimum: 25
        maximum: 250
        defaultValue: 100
        unit: "%"
    }

    ToggleSetting {
        visible: root.isOpen("response")
        settingKey: "envelopeShape"
        label: "Center swell"
        description: "The visualizer swells toward the middle, like classic voice assistants. Off spreads evenly across the width."
        defaultValue: true
    }

    SliderSetting {
        visible: root.astral && root.isOpen("response")
        settingKey: "reactivity"
        label: "Voice reactivity"
        description: "How strongly syllables kick the grains and speed up the ribbon while you speak."
        minimum: 0
        maximum: 300
        defaultValue: 150
        unit: "%"
    }

    SliderSetting {
        visible: root.astral && root.isOpen("response")
        settingKey: "rippleSpread"
        label: "Ripple spread"
        description: "Each syllable travels from the centre outward. 0% moves the whole ribbon at once."
        minimum: 0
        maximum: 200
        defaultValue: 100
        unit: "%"
    }

    SliderSetting {
        visible: root.astral && root.isOpen("response")
        settingKey: "peakBoost"
        label: "Peak brightness"
        description: "How hard loud moments bloom: larger grains with white-hot cores and a brighter nebula band. Quiet speech stays soft either way."
        minimum: 0
        maximum: 300
        defaultValue: 160
        unit: "%"
    }

    SliderSetting {
        visible: root.astral && root.isOpen("response")
        settingKey: "onsetSparkle"
        label: "Onset sparkle"
        description: "Flash and spark burst when a loud syllable starts suddenly. 0% turns it off."
        minimum: 0
        maximum: 200
        defaultValue: 100
        unit: "%"
    }

    // ── Equalizer ────────────────────────────────────────────────────
    SectionHeader { text: "Equalizer"; section: "equalizer"; visible: !root.astral }

    SliderSetting {
        visible: !root.astral && root.isOpen("equalizer")
        settingKey: "barCount"
        label: "Bars"
        minimum: 6
        maximum: 48
        defaultValue: 24
    }

    SelectionSetting {
        visible: !root.astral && root.isOpen("equalizer")
        settingKey: "colorMode"
        label: "Color"
        options: [
            {label: "Primary", value: "primary"},
            {label: "Secondary", value: "secondary"},
            {label: "Primary → Secondary sweep", value: "duo"},
            {label: "Error / Red", value: "error"},
            {label: "Custom", value: "custom"}
        ]
        defaultValue: "primary"
    }

    ColorSetting {
        visible: !root.astral && root.isOpen("equalizer")
        settingKey: "customColor"
        label: "Custom color"
        description: "Used when Color is Custom."
        defaultValue: Theme.primary
    }

    // ── Stardust ribbon ────────────────────────────────────────────────
    SectionHeader { text: "Stardust ribbon"; section: "ribbon"; visible: root.astral }

    SliderSetting {
        visible: root.astral && root.isOpen("ribbon")
        settingKey: "starCount"
        label: "Stars"
        description: "Number of grains in the ribbon."
        minimum: 40
        maximum: 600
        defaultValue: 220
    }

    SliderSetting {
        visible: root.astral && root.isOpen("ribbon")
        settingKey: "ribbonHeight"
        label: "Ribbon height"
        description: "How far the grains spread vertically at full volume."
        minimum: 20
        maximum: 150
        defaultValue: 100
        unit: "%"
    }

    SliderSetting {
        visible: root.astral && root.isOpen("ribbon")
        settingKey: "starSize"
        label: "Star size"
        minimum: 50
        maximum: 250
        defaultValue: 100
        unit: "%"
    }

    SliderSetting {
        visible: root.astral && root.isOpen("ribbon")
        settingKey: "twinkle"
        label: "Twinkle"
        description: "How much individual stars shimmer. 0% is steady light."
        minimum: 0
        maximum: 100
        defaultValue: 100
        unit: "%"
    }

    SliderSetting {
        visible: root.astral && root.isOpen("ribbon")
        settingKey: "bandGlow"
        label: "Nebula glow"
        description: "Soft band of light behind the ribbon."
        minimum: 0
        maximum: 200
        defaultValue: 100
        unit: "%"
    }

    // ── Drifting motes ─────────────────────────────────────────────────
    SectionHeader { text: "Drifting motes"; section: "motes"; visible: root.astral }

    SliderSetting {
        visible: root.astral && root.isOpen("motes")
        settingKey: "driftAmount"
        label: "Drift amount"
        description: "How many motes break off the crest at peaks. 0% turns drift off."
        minimum: 0
        maximum: 300
        defaultValue: 100
        unit: "%"
    }

    SliderSetting {
        visible: root.astral && root.isOpen("motes")
        settingKey: "driftSpeed"
        label: "Drift speed"
        minimum: 25
        maximum: 250
        defaultValue: 100
        unit: "%"
    }

    SliderSetting {
        visible: root.astral && root.isOpen("motes")
        settingKey: "maxMotes"
        label: "Max motes"
        description: "Upper limit on motes alive at once."
        minimum: 0
        maximum: 1500
        defaultValue: 500
    }

    // ── Constellation links ────────────────────────────────────────────
    SectionHeader { text: "Constellation links"; section: "links"; visible: root.astral }

    SelectionSetting {
        visible: root.astral && root.isOpen("links")
        settingKey: "linkDensity"
        label: "Connections"
        description: "Short-lived lines joining nearby stars. They form more often as you speak louder."
        options: [
            {label: "Off", value: "0"},
            {label: "Sparse", value: "1"},
            {label: "Woven", value: "2.2"},
            {label: "Dense", value: "4"}
        ]
        defaultValue: "1"
    }

    SliderSetting {
        visible: root.astral && root.isOpen("links")
        settingKey: "linkReach"
        label: "Link reach"
        description: "How far apart two stars can be and still connect."
        minimum: 40
        maximum: 250
        defaultValue: 100
        unit: "%"
    }

    SliderSetting {
        visible: root.astral && root.isOpen("links")
        settingKey: "linkLifetime"
        label: "Link lifetime"
        description: "How long a link holds before dissolving."
        minimum: 25
        maximum: 300
        defaultValue: 100
        unit: "%"
    }

    ToggleSetting {
        visible: root.astral && root.isOpen("links")
        settingKey: "constellations"
        label: "Constellations at peaks"
        description: "At loud peaks, links chain across 3–5 stars that light up in sequence."
        defaultValue: true
    }

    // ── Horizon ────────────────────────────────────────────────────────
    SectionHeader { text: "Horizon"; section: "horizon"; visible: root.astral }

    ToggleSetting {
        visible: root.astral && root.isOpen("horizon")
        settingKey: "horizon"
        label: "Planet horizon"
        description: "The dark limb of a planet rises behind the ribbon while recording, with an atmosphere rim that brightens at peaks. It keeps the stars readable over busy wallpapers."
        defaultValue: true
    }

    SliderSetting {
        visible: root.astral && root.isOpen("horizon")
        settingKey: "horizonOpacity"
        label: "Horizon opacity"
        minimum: 0
        maximum: 100
        defaultValue: 70
        unit: "%"
    }

    SliderSetting {
        visible: root.astral && root.isOpen("horizon")
        settingKey: "horizonShade"
        label: "Horizon darkness"
        description: "0% tints the planet with your palette; 100% is near black. Light mode always uses a pale planet."
        minimum: 0
        maximum: 100
        defaultValue: 90
        unit: "%"
    }

    SliderSetting {
        visible: root.astral && root.isOpen("horizon")
        settingKey: "planetSize"
        label: "Planet size"
        minimum: 60
        maximum: 200
        defaultValue: 100
        unit: "%"
    }

    SliderSetting {
        visible: root.astral && root.isOpen("horizon")
        settingKey: "rimGlow"
        label: "Rim glow"
        description: "Brightness of the atmosphere line. 0% turns it off."
        minimum: 0
        maximum: 200
        defaultValue: 100
        unit: "%"
    }

    SelectionSetting {
        visible: root.astral && root.isOpen("horizon")
        settingKey: "appearance"
        label: "Appearance"
        description: "Auto follows DankMaterialShell's light/dark mode. Light mode draws ink-toned stars on a pale planet instead of glowing ones on a dark planet."
        options: [
            {label: "Auto (follow theme)", value: "auto"},
            {label: "Dark", value: "dark"},
            {label: "Light", value: "light"}
        ]
        defaultValue: "auto"
    }

    // ── Colors ─────────────────────────────────────────────────────────
    SectionHeader { text: "Colors"; section: "colors"; visible: root.astral }

    SelectionSetting {
        visible: root.astral && root.isOpen("colors")
        settingKey: "palette"
        label: "Palette"
        description: "Colors sweep across the ribbon from left to right."
        options: [
            {label: "Theme (primary → secondary → tertiary)", value: "theme"},
            {label: "Theme duo (primary ↔ secondary)", value: "duo"},
            {label: "Theme primary only", value: "primary"},
            {label: "Astral (white-blue-violet)", value: "astral"},
            {label: "Ember (gold)", value: "ember"},
            {label: "Custom", value: "custom"}
        ]
        defaultValue: "theme"
    }

    ColorSetting {
        visible: root.astral && root.isOpen("colors")
        settingKey: "customColor1"
        label: "Custom color — left"
        description: "Used when Palette is Custom."
        defaultValue: Theme.primary
    }

    ColorSetting {
        visible: root.astral && root.isOpen("colors")
        settingKey: "customColor2"
        label: "Custom color — middle"
        defaultValue: Theme.secondary
    }

    ColorSetting {
        visible: root.astral && root.isOpen("colors")
        settingKey: "customColor3"
        label: "Custom color — right"
        defaultValue: Theme.tertiary
    }

    // ── Performance ────────────────────────────────────────────────────
    SectionHeader { text: "Performance"; section: "performance"; visible: root.astral }

    SelectionSetting {
        visible: root.astral && root.isOpen("performance")
        settingKey: "glowQuality"
        label: "Glow quality"
        description: "Full uses soft gradient halos. Soft and Minimal are cheaper for large widgets or slow machines."
        options: [
            {label: "Full", value: "2"},
            {label: "Soft", value: "1"},
            {label: "Minimal (cores only)", value: "0"}
        ]
        defaultValue: "2"
    }

    SelectionSetting {
        visible: root.astral && root.isOpen("performance")
        settingKey: "maxFps"
        label: "Frame rate cap"
        description: "Animation only runs while recording and while things settle afterwards."
        options: [
            {label: "30 fps", value: "30"},
            {label: "45 fps", value: "45"},
            {label: "60 fps", value: "60"},
            {label: "120 fps", value: "120"},
            {label: "Display rate", value: "240"}
        ]
        defaultValue: "60"
    }
}
