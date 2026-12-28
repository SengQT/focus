pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "timer.mjs" as Logic

Singleton {
    id: root
    property double endsAt: 0
    property double now: 0
    property string error: ""
    readonly property bool active: endsAt !== 0
    readonly property int left: Math.max(0, Math.ceil((endsAt - now) / 1000))
    readonly property bool finished: active && now >= endsAt
    readonly property string text: Logic.clockText(left)

    function start(hours, minutes, seconds) {
        if (active) return
        const total = Logic.toSeconds(hours, minutes, seconds)
        if (!Logic.isAllowed(total)) {
            error = "Set a time from 1 second to 24 hours"
            return
        }
        const started = Date.now()
        now = started
        endsAt = started + total * 1000
        error = save(endsAt + "\n") ? "" : "The timer runs, but it is not saved: a restart will lose it"
    }
    function stop() {
        endsAt = 0
        error = save("") ? "" : "Stopped, but not saved: the timer may come back after a restart"
    }
    function report(problem) {
        if (!error.includes(problem)) error = error === "" ? problem : error + "\n" + problem
    }
    function save(text) {
        file.failed = false
        file.setText(text)
        file.reload()
        file.waitForJob()
        return !file.failed && file.text() === text
    }

    Timer {
        interval: 200
        repeat: true
        running: root.active && !root.finished
        onTriggered: root.now = Date.now()
    }
    FileView {
        id: file
        property bool failed: false
        path: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share") + "/focus/ends-at"
        blockLoading: true
        blockWrites: true
        printErrors: false
        onSaveFailed: failed = true
        onLoadFailed: error => {
            if (error !== FileViewError.FileNotFound) root.error = "Couldn't read the saved timer: " + FileViewError.toString(error)
        }
    }
    Component.onCompleted: {
        now = Date.now()
        const end = Logic.parseEnd(file.text(), now)
        if (isNaN(end)) report("The saved timer is damaged and can't go on")
        else endsAt = end
    }
}
