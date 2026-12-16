-- ##################
--      BORDERS
-- ##################

hl.config({
    general = {
        gaps_in          = 2,
        gaps_out         = 5,
        border_size      = 2,
        col              = {
            active_border   = { colors = { primary, on_primary }, angle = 90 },
            inactive_border = on_primary,
        },
        resize_on_border = true,
        allow_tearing    = false,
        layout           = "scrolling",
    },
    input = {
        touchpad = {
            clickfinger_behavior = true,
            disable_while_typing = true,
            scroll_factor = 0.3,
        }
    }
})

-- ##################
--      LAYOUT
-- ##################
hl.config({
    scrolling = {
        column_width = 0.9,
        explicit_column_widths = 0.333,
        0.5,
        0.667,
        0.9,
        1.0,
        fullscreen_on_one_column = true,
        follow_focus = true,
        follow_min_visible = 0.3,
        focus_fit_method = 0,
    }
})
