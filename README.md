# Focus

A countdown next to the clock, from 1 second to 24 hours.
For Hyprland, made with [Quickshell](https://quickshell.org).

![The countdown to the left of the clock, bottom right](screenshots/pill.webp)

![The card for setting hours, minutes and seconds](screenshots/set.webp)

| Do this | Result |
|---|---|
| `Super + Shift + F` | Opens the timer. Type hours, minutes and seconds (`Tab` moves between them), `Enter` starts |
| `Super + Shift + F` or click the countdown | Opens it with a Stop button. `Esc` closes it and the timer goes on |

While it runs it stays at the bottom right, on every workspace and over fullscreen windows, also when the clock is hidden. At the end you get a notification and a sound that rings up to 20 times. Click the notification or press **Done** to clear it. Closing the notification only stops the sound.

The timer goes by the clock: it keeps counting through sleep and restarts, and rings when the laptop is awake again.

## Install

Needs `quickshell`, `pipewire`, `libnotify`, a notification daemon, `sound-theme-freedesktop` and Adwaita Sans.

Run `./install.sh`, then add this to `~/.config/hypr/hyprland.lua` and log in again:

```lua
dofile(os.getenv("HOME") .. "/.config/quickshell/focus/hypr.lua")
```

It uses the colours of the current sakura theme, or Pixel Sakura's if there is none.
