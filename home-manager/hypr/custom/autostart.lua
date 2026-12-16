-- ##################
--      AUTOSTART
-- ##################
hl.on("hyprland.start", function()
    hl.exec_cmd("rquickshare")
    hl.timer(function()
        hl.exec_cmd("ferdium", { workspace = "special:messaging silent" })
        hl.exec_cmd("signal-desktop", { workspace = "special:messaging silent" })
    end, { timeout = 50, type = "oneshot" })
    hl.dsp.window.move({ workspace = "special:messaging", follow = false, window = "class:signal" })
    hl.dsp.window.move({ workspace = "special:messaging", follow = false, window = "class:ferdium" })
    hl.exec_cmd("thunderbird", { workspace = "9 silent" })
    hl.exec_cmd("hyprlock")
end)
