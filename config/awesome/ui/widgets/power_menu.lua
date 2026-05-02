local awful     = require("awful")
local wibox     = require("wibox")
local gears     = require("gears")
local beautiful = require("beautiful")
local dpi       = require("beautiful.xresources").apply_dpi

local function make_button(icon, label, color, action)
    local btn_icon = wibox.widget({
        markup  = string.format('<span font="JetBrainsMono Nerd Font 20" foreground="%s">%s</span>', color, icon),
        align   = "center",
        valign  = "center",
        widget  = wibox.widget.textbox,
    })

    local btn_label = wibox.widget({
        markup  = string.format('<span font="JetBrainsMono Nerd Font 9" foreground="#6a8ab0">%s</span>', label),
        align   = "center",
        valign  = "center",
        widget  = wibox.widget.textbox,
    })

    local btn_bg = wibox.widget({
        {
            btn_icon,
            top    = dpi(10),
            bottom = dpi(10),
            left   = dpi(10),
            right  = dpi(10),
            widget = wibox.container.margin,
        },
        bg     = color .. "20",
        shape  = function(cr,w,h) gears.shape.rounded_rect(cr,w,h,dpi(12)) end,
        widget = wibox.container.background,
        forced_width  = dpi(54),
        forced_height = dpi(54),
    })

    -- hover effect
    btn_bg:connect_signal("mouse::enter", function()
        btn_bg.bg = color .. "44"
    end)
    btn_bg:connect_signal("mouse::leave", function()
        btn_bg.bg = color .. "20"
    end)

    btn_bg:buttons(gears.table.join(
        awful.button({}, 1, action)
    ))

    local widget = wibox.widget({
        {
            btn_bg,
            halign = "center",
            widget = wibox.container.place,
        },
        {
            btn_label,
            halign = "center",
            widget = wibox.container.place,
        },
        layout  = wibox.layout.fixed.vertical,
        spacing = dpi(4),
    })

    return widget
end

local popup = nil

local function create_popup(s)
    if popup then
        popup.visible = not popup.visible
        return
    end

    local title = wibox.widget({
        markup = '<span font="JetBrainsMono Nerd Font Bold 9" foreground="#4a6fa5">  POWER MENU</span>',
        align  = "center",
        widget = wibox.widget.textbox,
    })

    local divider = wibox.widget({
        widget        = wibox.container.background,
        forced_height = dpi(1),
        bg            = "#1a2a45",
    })

    local buttons = wibox.widget({
        make_button("󰌾", "lock",      "#4a6fa5", function()
            popup.visible = false
            awful.spawn("bash /home/musk/.config/awesome/scripts/lock.sh")
        end),
        make_button("󰤄", "sleep",     "#6a8ab0", function()
            popup.visible = false
            awful.spawn("systemctl suspend")
        end),
        make_button("󰒲", "hibernate", "#7aa070", function()
            popup.visible = false
            awful.spawn("systemctl hibernate")
        end),
        make_button("󰑓", "reboot",    "#e67e22", function()
            popup.visible = false
            awful.spawn("systemctl reboot")
        end),
        make_button("⏻", "shutdown",  "#c0392b", function()
            popup.visible = false
            awful.spawn("systemctl poweroff")
        end),
        layout  = wibox.layout.fixed.horizontal,
        spacing = dpi(10),
    })

    popup = awful.popup({
        screen  = s,
        visible = true,
        ontop   = true,
        type    = "popup_menu",
        bg      = beautiful.transparent,
        placement = awful.placement.centered,
        widget  = {
            {
                {
                    title,
                    divider,
                    {
                        buttons,
                        halign = "center",
                        widget = wibox.container.place,
                    },
                    layout  = wibox.layout.fixed.vertical,
                    spacing = dpi(12),
                },
                top    = dpi(16),
                bottom = dpi(16),
                left   = dpi(20),
                right  = dpi(20),
                widget = wibox.container.margin,
            },
            bg     = "#0d1220f0",
            shape  = function(cr,w,h) gears.shape.rounded_rect(cr,w,h,dpi(16)) end,
            border_color = "#2a3a5a",
            border_width = dpi(1),
            widget = wibox.container.background,
        },
    })

    -- click outside to close
    popup:connect_signal("mouse::leave", function()
        popup.visible = false
        popup = nil
    end)
end

return create_popup
