import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root
    readonly property bool due: Countdown.finished
    readonly property int maxRings: 20
    property int rings: 0
    property bool silenced: false

    onDueChanged: due ? begin() : end()
    Component.onCompleted: if (due && !note.running) begin()

    function begin() {
        rings = 0
        silenced = false
        note.started = false
        note.running = true
    }
    function end() {
        player.running = false
        if (!note.running) return
        note.closing = true
        note.signal(2)
    }

    Timer {
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: root.due && !root.silenced && root.rings < root.maxRings
        onTriggered: {
            if (player.running) return
            root.rings++
            player.started = false
            player.running = true
        }
    }
    Process {
        id: player
        property bool started: false
        readonly property string problem: "Couldn't play the alarm sound"
        command: ["pw-play", "/usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga"]
        onStarted: started = true
        onRunningChanged: if (!running && !started) Countdown.report(problem)
        onExited: code => { if (code !== 0 && root.due && !root.silenced) Countdown.report(problem) }
    }
    Process {
        id: note
        property bool started: false
        property bool closing: false
        readonly property string problem: "Couldn't show the notification"
        command: ["notify-send", "--app-name=Focus", "--urgency=critical", "--action=default=Done", "--action=done=Done", "Time is up"]
        stdout: StdioCollector { id: answer }
        onStarted: started = true
        onRunningChanged: if (!running && !started) Countdown.report(problem)
        onExited: code => {
            if (root.due && !closing) {
                if (code !== 0) Countdown.report(problem)
                else if (answer.text.trim() !== "") Countdown.stop()
                else {
                    root.silenced = true
                    player.running = false
                }
            }
            closing = false
        }
    }
}
