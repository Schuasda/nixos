local mainMod = "SUPER" -- Sets "Windows" key as main modifier
-- ##################
--      KEYBINDS
-- ##################
-- workspaces
hl.bind(mainMod .. " + ALT + 1", hl.dsp.workspace.move({ workspace = e, monitor = 0 })) -- Move active workspace to monitor 0 (builtin)
hl.bind(mainMod .. " + ALT + 2", hl.dsp.workspace.move({ workspace = e, monitor = 1 })) -- Move active workspace to monitor 1 (external 1)
hl.bind(mainMod .. " + ALT + 3", hl.dsp.workspace.move({ workspace = e, monitor = 2 })) -- Move active workspace to monitor 2 (external 2)
hl.bind(mainMod .. " + ALT + 4", hl.dsp.workspace.move({ workspace = e, monitor = 3 })) -- Move active workspace to monitor 2 (external 2)

hl.unbind(mainMod .. " + Tab")
hl.unbind(mainMod .. " + CTRL + RETURN")
hl.unbind(mainMod .. " + SPACE")
hl.unbind(mainMod .. " + J")
hl.unbind(mainMod .. " + K")
-- hl.unbind(mainMod .. " + CTRL + L")
hl.unbind(mainMod .. " + SHIFT + H")

hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd("~/.config/ml4w/scripts/ml4w-launcher"),
    { description = "Open application launcher" })
hl.bind(mainMod .. " + Tab", hl.dsp.focus({ workspace = "previous" }), { description = "Focus previous workspace" })

hl.bind(mainMod .. " + CTRL + Tab", hl.dsp.exec_cmd("qs -p ~/.local/share/quickshell-overview ipc call overview toggle"),
    { description = "Open Select Window Menu" })

hl.unbind(mainMod .. " + mouse_down")
hl.unbind(mainMod .. " + mouse_up")
hl.bind(mainMod .. " + SHIFT + mouse_down", hl.dsp.focus({ workspace = "e+1" }),
    { description = "Switch to next workspace" })
hl.bind(mainMod .. " + SHIFT + mouse_up", hl.dsp.focus({ workspace = "e-1" }),
    { description = "Switch to previous workspace" })

hl.bind(mainMod .. " + A", hl.dsp.workspace.toggle_special("messaging"),
    { description = "Toggle special workspace messaging" })
hl.bind(mainMod .. " + Y", hl.dsp.exec_cmd("kitty yazi"), { description = "Open yazi" })
-- hl.bind(mainMod .. " + CTRL + L", hl.dsp.exec_cmd("pidof hyprlock || hyprlock"), { description = "Lock Screen" })

-- Mouse side buttons: copy / paste
hl.bind("mouse:275", hl.dsp.send_shortcut({ mods = "CTRL", key = "c" }), { description = "Copy with mouse side button" })
hl.bind("mouse:276", hl.dsp.send_shortcut({ mods = "CTRL", key = "v" }), { description = "Paste with mouse side button" })

-- Plugins
hl.bind(mainMod .. " + l", hl.dsp.layout("focus r"))
hl.bind(mainMod .. " + h", hl.dsp.layout("focus l"))
hl.bind(mainMod .. " + SHIFT + l", hl.dsp.layout("swapcol r"))
hl.bind(mainMod .. " + SHIFT + h", hl.dsp.layout("swapcol l"))
hl.bind(mainMod .. " + mouse_up", hl.dsp.layout("move +col"))
hl.bind(mainMod .. " + mouse_down", hl.dsp.layout("move -col"))
hl.bind(mainMod .. " + CTRL + left", hl.dsp.layout("colresize -conf"))
hl.bind(mainMod .. " + CTRL + right", hl.dsp.layout(" colresize +conf"))
hl.bind(mainMod .. " + CTRL + SHIFT + left", hl.dsp.layout(" colresize -0.1"))
hl.bind(mainMod .. " + CTRL + SHIFT + right", hl.dsp.layout(" colresize +0.1"))

-- suspend on lid close
-- hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd("hyprlock"))
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd("sleep 0.5 & systemctl suspend"))

-- testing
hl.bind(mainMod .. " + SHIFT + T",
    hl.dsp.exec_cmd("sleep 0.5 & systemctl suspend"))
-- hl.bind(mainMod .. " + SHIFT + T",
--     hl.dsp.exec_cmd("notify-send 'among us'"),
--     { description = "test shit" })
