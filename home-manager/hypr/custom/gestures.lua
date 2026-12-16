hl.gesture({
    fingers = 3,
    direction = "vertical",
    action = "unset"
})

hl.gesture({
    fingers = 3,
    direction = "up",
    action = function()
        -- hl.dsp.exec_cmd("~/.config/ml4w/scripts/ml4w-toggle-scratchpad-window")
        hl.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+")
    end
})

hl.gesture({
    fingers = 3,
    direction = "down",
    action = function()
        -- hl.dsp.exec_cmd("~/.config/ml4w/scripts/ml4w-toggle-scratchpad-window")
        hl.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%-")
    end
})

hl.gesture({
    fingers = 4,
    direction = "horizontal",
    action = "workspace"
})

hl.gesture({
    fingers = 4,
    direction = "up",
    action = function()
        hl.exec_cmd("qs -p ~/.local/share/quickshell-overview ipc call overview toggle")
    end
})
