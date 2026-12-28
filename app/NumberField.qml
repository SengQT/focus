import QtQuick

Column {
    id: root
    required property string label
    property alias text: input.text
    signal accepted()
    function edit() { input.forceActiveFocus() }
    spacing: 4

    Rectangle {
        width: 88
        height: 64
        radius: Math.min(8, Theme.radius)
        color: "transparent"
        border.width: input.activeFocus ? 2 : 1
        border.color: input.activeFocus ? Theme.accentText : Theme.steel
        TextInput {
            id: input
            anchors.fill: parent
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            activeFocusOnTab: true
            selectByMouse: true
            maximumLength: 2
            validator: RegularExpressionValidator { regularExpression: /[0-9]{0,2}/ }
            inputMethodHints: Qt.ImhDigitsOnly
            color: Theme.slate
            selectionColor: Theme.accentText
            selectedTextColor: Theme.mist
            font { family: Theme.textFont; pixelSize: 36; features: ({ "tnum": 1 }) }
            Accessible.role: Accessible.EditableText
            Accessible.name: root.label
            onActiveFocusChanged: if (activeFocus) selectAll()
            onAccepted: {
                root.accepted()
                selectAll()
            }
            MouseArea {
                anchors.fill: parent
                enabled: !input.activeFocus
                cursorShape: Qt.IBeamCursor
                onClicked: root.edit()
            }
        }
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.label
        color: Theme.steel
        font { family: Theme.textFont; pixelSize: 13 }
    }
}
