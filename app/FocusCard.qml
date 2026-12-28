import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root
    property bool open: false

    function toggle() {
        Theme.reload()
        open = !open
    }
    function start() {
        if (!open) return
        Countdown.start(hours.text, minutes.text, seconds.text)
        if (Countdown.active && Countdown.error === "") open = false
    }
    function stop() {
        Countdown.stop()
        open = Countdown.error !== ""
    }
    function placeFocus() {
        if (!open) return
        if (Countdown.finished) endButton.forceActiveFocus()
        else if (Countdown.active) card.forceActiveFocus()
        else minutes.edit()
    }
    onOpenChanged: {
        if (!open && !Countdown.active) Countdown.error = ""
        placeFocus()
    }
    Connections {
        target: Countdown
        function onActiveChanged() { root.placeFocus() }
        function onFinishedChanged() { root.placeFocus() }
    }

    visible: open
    screen: Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.namespace: "focus-timer-card"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    MouseArea {
        anchors.fill: parent
        onClicked: root.open = false
    }

    Rectangle {
        id: card
        x: Math.round((root.width - width) / 2)
        y: Math.round((root.height - height) / 2)
        width: 344
        height: body.implicitHeight + 48
        radius: Math.min(10, Theme.radius)
        color: Theme.mist
        border.width: 1
        border.color: Qt.alpha(Theme.slate, 0.18)
        KeyNavigation.tab: endButton
        Keys.onEscapePressed: root.open = false

        MouseArea { anchors.fill: parent }

        Column {
            id: body
            anchors.centerIn: parent
            spacing: 20

            Row {
                visible: !Countdown.active
                spacing: 16
                NumberField { id: hours; label: "Hours"; text: "0"; onAccepted: root.start() }
                NumberField { id: minutes; label: "Minutes"; text: "25"; onAccepted: root.start() }
                NumberField { id: seconds; label: "Seconds"; text: "0"; onAccepted: root.start() }
            }
            Text {
                visible: Countdown.active
                anchors.horizontalCenter: parent.horizontalCenter
                text: Countdown.finished ? "Time is up" : Countdown.text
                color: Theme.slate
                font { family: Theme.textFont; pixelSize: 52; features: ({ "tnum": 1 }) }
                Accessible.role: Countdown.finished ? Accessible.AlertMessage : Accessible.StaticText
                Accessible.name: text
            }
            ErrorText { message: Countdown.error; width: 296 }
            TextButton {
                visible: !Countdown.active
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Start"
                font.pixelSize: 18
                onClicked: root.start()
            }
            TextButton {
                id: endButton
                visible: Countdown.active
                anchors.horizontalCenter: parent.horizontalCenter
                text: Countdown.finished ? "Done" : "Stop"
                font.pixelSize: 18
                onClicked: root.stop()
            }
        }
    }
}
