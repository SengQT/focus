import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

PanelWindow {
    id: root
    property bool windowHere: (Hyprland.focusedWorkspace?.toplevels.values.length ?? 0) > 0
    readonly property int clockWidth: 228
    readonly property int bigClockBottom: 298
    readonly property string text: !Countdown.active ? (Countdown.error !== "" && !cardOpen ? "Timer problem" : windowHere ? "Focus" : Countdown.text) : (Countdown.finished ? "Time is up" : Countdown.text) + (Countdown.error !== "" ? "  !" : "")
    required property bool cardOpen
    signal clicked()

    screen: Quickshell.screens[0]
    anchors { top: !root.windowHere; bottom: root.windowHere; right: root.windowHere }
    margins { top: bigClockBottom + 12; bottom: 10; right: 10 + clockWidth + 8 } // qmllint disable missing-property
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: words.implicitWidth + 36
    implicitHeight: windowHere ? 57 : words.implicitHeight + 16
    color: "transparent"
    WlrLayershell.namespace: "focus-timer"
    WlrLayershell.layer: windowHere ? WlrLayer.Overlay : WlrLayer.Bottom
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    Rectangle {
        anchors.fill: parent
        radius: 18
        color: root.windowHere ? Qt.alpha(Theme.mist, 0.85) : "transparent"
        border.width: root.windowHere ? 1 : 0
        border.color: Countdown.error !== "" && !root.cardOpen ? Theme.sun : Theme.glassEdge
        Accessible.role: Accessible.Button
        Accessible.name: "Focus timer: " + root.text
        Accessible.description: Countdown.error
        Accessible.onPressAction: root.clicked()
        Text {
            id: words
            anchors.centerIn: parent
            text: root.text
            color: Countdown.finished || area.containsMouse ? Theme.accentText : root.windowHere ? Theme.slate : Theme.clock
            style: root.windowHere ? Text.Normal : Text.Outline
            styleColor: Theme.clockShadow
            font {
                family: root.windowHere ? Theme.textFont : "JetBrainsMono Nerd Font"
                pixelSize: root.windowHere ? 13 : 64
                weight: root.windowHere ? Font.DemiBold : Font.ExtraBold
                features: ({ "tnum": 1 })
            }
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
    }
}
