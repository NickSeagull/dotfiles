-- Shades of Purple original: yellow accent, editor purple and dark chrome.
hl.config({
    general = {
        gaps_in = 4,
        gaps_out = 8,
        border_size = 2,
        col = {
            active_border = "rgb(fad000)",
            inactive_border = "rgb(2d2b55)",
        },
    },
    decoration = {
        rounding = 6,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        fullscreen_opacity = 1.0,
        blur = { enabled = false },
        dim_inactive = false,
    },
    -- Adwaita ships XCursor images, not a Hyprcursor theme.
    cursor = { enable_hyprcursor = false },
    animations = { enabled = true },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        background_color = "rgb(1e1e3f)",
    },
})

hl.animation({ leaf = "global", enabled = true, speed = 1.5, bezier = "default" })
hl.animation({ leaf = "border", enabled = false })

hl.window_rule({
    name = "workstation-modal-dialog",
    match = { modal = true },
    float = true,
})
hl.window_rule({
    name = "workstation-gtk-portal-dialog",
    match = { initial_class = "^xdg-desktop-portal-gtk$" },
    float = true,
})
