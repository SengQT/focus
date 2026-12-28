# Focus

Quickshell countdown timer: `TimerPill.qml` (countdown beside the clock), `FocusCard.qml` (set and stop), `Countdown.qml` (state, saved as an end time in `~/.local/share/focus/ends-at`), `Alarm.qml` (sound and notification).
`Theme`, `TextButton` and `ErrorText` are copies from Distraction Note (`~/Projects/distraction-note`): a fix in one usually belongs in the others.

- `~/.config/quickshell/focus` links to `app/`, so a saved edit is live at once.
- Never open the card for a test while the user is typing: it takes the keyboard. `test/test-app` runs the real card offscreen with a fake sound and notification; `SHOTS=<folder> test/test-app` keeps the screenshots.
- The pill is placed left of the sakura corner clock by a fixed width. 228 px fits its widest text (227 px, "Wed 04 May 2026   04:44 AM"); a new clock font or format needs `clockWidth` in `TimerPill.qml` changed too.
- On an empty workspace it sits under the sakura desktop clock, whose layer ends at y 298 (`bigClockBottom`).
- `Theme.qml` has two roles more than the other copies: `clock` and `clockShadow`.
- Keys do not reach a window in headless Weston, so key tests run on Qt's offscreen platform.
- A background job in a script ignores SIGINT, which `Alarm.qml` uses to close the notification. The test restores it with `env --default-signal=INT`.
