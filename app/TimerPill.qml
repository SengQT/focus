import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root
    readonly property int clockWidth: 212
    readonly property string text: !Countdown.active ? "Timer problem" : (Countdown.finished ? "Time is up" : Countdown.text) + (Countdown.error !== "" ? "  !" : "")
    required property bool cardOpen
    signal clicked()

    visible: Countdown.active || Countdown.error !== "" && !cardOpen
    screen: Quickshell.screens[0]
    anchors { bottom: true; right: true }
    margins { bottom: 10; right: 10 + clockWidth + 8 } // qmllint disable missing-property
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: words.implicitWidth + 36
    implicitHeight: 57
    color: "transparent"
    WlrLayershell.namespace: "focus-timer"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    Rectangle {
        anchors.fill: parent
        radius: 18
        color: Qt.alpha(Theme.mist, 0.85)
        border.width: 1
        border.color: Countdown.error !== "" ? Theme.sun : Theme.glassEdge
        Accessible.role: Accessible.Button
        Accessible.name: "Focus timer: " + root.text
        Accessible.description: Countdown.error
        Accessible.onPressAction: root.clicked()
        Text {
            id: words
            anchors.centerIn: parent
            text: root.text
            color: Countdown.finished || area.containsMouse ? Theme.accentText : Theme.slate
            font { family: Theme.textFont; pixelSize: 13; weight: Font.DemiBold; features: ({ "tnum": 1 }) }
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
