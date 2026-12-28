# Focus

A countdown next to the clock, from 1 second to 24 hours.
For Hyprland, made with [Quickshell](https://quickshell.org).

![The countdown to the left of the clock, bottom right](screenshots/pill.webp)

![The card for setting hours, minutes and seconds](screenshots/set.webp)

| Do this | Result |
|---|---|
| Click **Focus** next to the clock, or `Super + Shift + F` | Opens the timer. Type hours, minutes and seconds (`Tab` moves between them), `Enter` starts |
| The same while it runs | Opens it with a Stop button. `Esc` closes it and the timer goes on |

With a window open it sits next to the clock at the bottom right, also over fullscreen windows. On an empty workspace it moves to the middle, under the big clock. At the end you get a notification and a sound that rings up to 20 times. Click the notification or press **Done** to clear it. Closing the notification only stops the sound.

The timer goes by the clock: it keeps counting through sleep and restarts, and rings when the laptop is awake again.

## Install

Needs `quickshell`, `pipewire`, `libnotify`, a notification daemon, `sound-theme-freedesktop` and Adwaita Sans.

Run `./install.sh`, then add this to `~/.config/hypr/hyprland.lua` and log in again:

```lua
dofile(os.getenv("HOME") .. "/.config/quickshell/focus/hypr.lua")
```

It uses the colours of the current sakura theme, or Pixel Sakura's if there is none.
