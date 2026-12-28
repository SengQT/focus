//@ pragma Env QT_QUICK_BACKEND=software
import Quickshell
import Quickshell.Io

ShellRoot {
    IpcHandler {
        target: "theme"
        function reload(): void { Theme.reload() }
    }
    IpcHandler {
        target: "timer"
        function toggle(): void { card.toggle() }
    }
    FocusCard { id: card }
    TimerPill { cardOpen: card.open; onClicked: card.toggle() }
    Alarm { id: alarm }
}
