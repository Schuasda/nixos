-- ##################
--      MONITORS
-- ##################
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto-up",
    scale = 1
})

-- Integrated Laptop Display
hl.monitor {
    output = "eDP-1",
    mode = "2560x1600@60",
    position = "0x0",
    scale = "1.25",
    bitdepth = 10,
    vrr = 2,
}

-- Bachappen
hl.monitor {
    output = "desc:ASUSTek COMPUTER INC VG27A K7LMQS068184",
    mode = "2560x1440@60",
    position = "-2560x0",
    bitdepth = 10,
    vrr = 2,
}
hl.monitor {
    output = "desc:Samsung Electric Company S24B350 0x30313638",
    position = "auto-left",
}

-- Philips monitor - Wohnung RGG
hl.monitor {
    output = "desc:Philips Consumer Electronics Company Philips 236V4 UHB1243001761",
    position = "auto-right",
}

-- Dual PHL 240B9 above eDP-1 (seam at x=1024, centered over 2560/1.25 = 2048px wide eDP-1)
hl.monitor {
    output = "desc:Philips Consumer Electronics Company PHL 240B9 AU12220000844",
    mode = "preferred",
    position = "-896x-1200",
    scale = 1,
}
hl.monitor {
    output = "desc:Philips Consumer Electronics Company PHL 240B9 AU12220000852",
    mode = "preferred",
    position = "1024x-1200",
    scale = 1,
}

-- --- LBS ---
-- Iiyama
hl.monitor {
    output = "desc:Iiyama North America PLE2483H 1130753121906",
    position = "auto-up",
}
hl.monitor {
    output = "desc:Iiyama North America PLE2483H-DP 1138791861640",
    position = "auto-up",
}

-- Dell monitors
-- hl.monitor {
--     output = "desc:Dell Inc. DELL P2411H NRPP516A1T4U",
--     position = "auto-up",
-- }
hl.monitor {
    output = "desc:Dell Inc. DELL P2411H NRPP516A1RWU",
    position = "auto-up",
}
hl.monitor {
    output = "desc:Dell Inc. DELL P2411H NRPP516A0NNU",
    position = "auto-up",
}
hl.monitor {
    output = "desc:Dell Inc. DELL P2412H TTMDG24U05UU",
    position = "auto-up",
}
