hl.on("hyprland.start", function () hl.exec_cmd("env MALLOC_CONF=narenas:1 qs -c focus") end)
hl.bind("SUPER + SHIFT + F", hl.dsp.exec_cmd("qs -c focus ipc call timer toggle"))  -- focus timer: set, look at or stop the countdown
hl.layer_rule({
    name  = "focus-timer",
    match = { namespace = "^focus-timer$" },
    blur         = true,
    ignore_alpha = 0.1,
    no_anim      = true,
})
