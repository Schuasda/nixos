-- ##################
--    WINDOW RULES
-- ##################
hl.window_rule({
    name = "kitty scroll factor",
    tag = "kitty",
    match = {
        class = "kitty",
    },
    scroll_touchpad = 2.0,
})

hl.window_rule({
    name = "qalculate-floating",
    match = {
        class = ".*[Qq]alculate.*",
    },
    float = true,
    center = true,
    size = "500 700",
})
