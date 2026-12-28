import QtQuick
import QtTest
import Quickshell

ShellRoot {
    id: root
    property bool failed: false
    readonly property string phase: Quickshell.env("PHASE")
    readonly property string out: Quickshell.env("T")

    function check(name, passed) {
        if (passed) return
        failed = true
        console.log("FAIL:", name, "|", Countdown.text, "active", Countdown.active, "finished", Countdown.finished, "error", Countdown.error, "rings", alarm.rings)
    }
    function type(keys) { for (const key of keys) test.keyClick(key) }
    function shot(name, window) {
        test.wait(250)
        test.grabImage((window ?? card).contentItem).save(out + "/" + name + ".png")
    }

    FocusCard { id: card }
    TimerPill { id: pill; cardOpen: card.open; onClicked: card.toggle() }
    Alarm { id: alarm; onDueChanged: root.dues++ }
    property int dues: 0

    TestCase {
        id: test
        parent: card.contentItem
        when: pill.backingWindowVisible
        function test_app() {
            pill.windowHere = true
            if (root.phase === "first") {
                root.check("something to click before any timer", pill.text === "Focus")
                root.shot("pill-idle", pill)
                test.mouseClick(pill.contentItem)
                test.tryVerify(() => card.backingWindowVisible, 2000)
            }
            if (root.phase === "first") root.first()
            else if (root.phase === "restart") root.restart()
            else if (root.phase === "readonly") root.readOnly()
            else root.notification(root.phase)
            console.log("phase", root.phase, root.failed ? "FAILED" : "ok")
            Qt.quit()
        }
    }

    function first() {
        shot("set")
        type("0")
        test.keyClick(Qt.Key_Return)
        check("zero is refused", !Countdown.active && Countdown.error !== "" && card.open && pill.text === "Focus")
        shot("refused")
        test.keyClick(Qt.Key_Escape)
        card.toggle()
        check("an old error is gone after reopening", card.open && Countdown.error === "")
        test.keyClick(Qt.Key_Tab, Qt.ShiftModifier)
        type("24")
        test.keyClick(Qt.Key_Tab)
        test.keyClick(Qt.Key_Tab)
        type("1")
        test.keyClick(Qt.Key_Return)
        check("a second over 24 hours is refused", !Countdown.active && Countdown.error !== "")
        type("0")
        test.keyClick(Qt.Key_Return)
        check("24 hours starts and closes", Countdown.text === "24:00:00" && Countdown.error === "" && !card.open)
        check("starting does not ring", alarm.rings === 0 && !alarm.due && dues === 0)
        const end = Countdown.endsAt
        Countdown.start("0", "1", "0")
        check("a second start changes nothing", Countdown.endsAt === end)
        test.wait(1300)
        check("it counts", Countdown.text === "23:59:58" || Countdown.text === "23:59:59")
        check("the pill counts", pill.text === Countdown.text)
        shot("pill", pill)
        const small = pill.implicitHeight
        pill.windowHere = false
        check("bigger under the clock on an empty workspace", pill.implicitHeight > small && pill.text === Countdown.text)
        pill.windowHere = true
        card.toggle()
        shot("running-open")
        test.keyClick(Qt.Key_Space)
        check("a stray key does not stop it", Countdown.active)
        test.keyClick(Qt.Key_Escape)
        check("escape closes, timer goes on", !card.open && Countdown.active)
        card.toggle()
        test.keyClick(Qt.Key_Tab)
        test.keyClick(Qt.Key_Return)
        test.keyClick(Qt.Key_Return)
        check("stop closes, a second Enter starts nothing", !Countdown.active && !card.open && Countdown.error === "")
        pill.windowHere = false
        check("an empty workspace shows time, not a word", pill.text === "00:00:00")
        pill.windowHere = true
        card.toggle()
        test.mouseClick(card.contentItem, card.width / 2 - 104, card.height / 2 - 40)
        type("3")
        test.keyClick(Qt.Key_Return)
        check("typing after a click replaces the number", Countdown.left > 3 * 3600 - 5 && Countdown.left <= 3 * 3600)
        Countdown.stop()
        Countdown.start("0", "0", "4")
        check("short timer saved", Countdown.active && Countdown.error === "")
    }
    function restart() {
        check("the timer survived a restart", Countdown.active)
        test.tryVerify(() => Countdown.finished, 6000)
        check("ends on time", Date.now() >= Countdown.endsAt && Date.now() - Countdown.endsAt < 1000)
        test.tryVerify(() => alarm.rings >= 2, 5000)
        check("the pill says it", pill.text === "Time is up")
        shot("pill-finished", pill)
        check("the end does not take the keyboard", !card.open)
        test.mouseClick(pill.contentItem)
        test.tryVerify(() => card.backingWindowVisible, 2000)
        shot("finished")
        test.keyClick(Qt.Key_Return)
        check("done clears it", !Countdown.active && !card.open && pill.text === "Focus")
        const rings = alarm.rings
        test.wait(2300)
        check("done silences it", alarm.rings === rings)
    }
    function notification(answer) {
        Countdown.start("0", "0", "1")
        test.tryVerify(() => alarm.rings >= 1, 3000)
        if (answer === "done") test.tryVerify(() => !Countdown.active, 5000)
        if (answer === "closed") {
            test.tryVerify(() => alarm.silenced, 5000)
            const rings = alarm.rings
            test.wait(2300)
            check("closing the notification only silences it", Countdown.finished && alarm.rings === rings)
        }
        if (answer === "broken" || answer === "missing") {
            test.tryVerify(() => Countdown.error.includes("sound") && Countdown.error.includes("notification"), 5000)
            test.tryVerify(() => alarm.rings >= 2, 5000)
            check("the timer stays finished and the pill marks the problem", Countdown.finished && pill.text === "Time is up  !")
        }
        Countdown.stop()
    }
    function readOnly() {
        check("a saved timer is loaded", Countdown.active)
        Countdown.stop()
        check("stops unsaved and says so", !Countdown.active && Countdown.error !== "")
        card.open = false
        Countdown.report("late problem")
        check("a problem shows while the card is closed", pill.text === "Timer problem" && !card.visible)
        Countdown.start("0", "0", "30")
        check("runs unsaved and says so", Countdown.active && Countdown.error !== "")
    }
}
