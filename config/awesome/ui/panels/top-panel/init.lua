local awful = require("awful")
local gears = require("gears")
local wibox = require("wibox")
local beautiful = require("beautiful")
local xresources = require("beautiful.xresources")
local dpi = xresources.apply_dpi
local helpers = require("helpers")
local widgets = require("ui.widgets")
local cpu_spark   = require("ui.widgets.cpu_spark")
local power_menu  = require("ui.widgets.power_menu")
local wbutton = require("ui.widgets.button")
local animation = require("modules.animation")

--- Modern Top Panel
--- ~~~~~~~~~~~~~~~~~~~


return function(s)
	--- Widgets
	--- ~~~~~~~~~~
	s.clock = require("ui.panels.top-panel.clock")(s)
	s.battery = require("ui.panels.top-panel.battery")()
	s.network = require("ui.panels.top-panel.network")()

	--- Tasklist (minimized windows)
	--- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
	local function task_list(s)
		local tasklist_buttons = gears.table.join(
			awful.button({}, 1, function(c)
				if c.minimized then
					c.minimized = false
				client.focus = c
					c:raise()
				else
					c.minimized = true
				end
			end)
		)
		return awful.widget.tasklist({
			screen = s,
			filter = awful.widget.tasklist.filter.minimizedcurrenttags,
			buttons = tasklist_buttons,
			style = { bg_normal = beautiful.wibar_bg, fg_normal = beautiful.accent },
			layout = { layout = wibox.layout.fixed.horizontal },
			widget_template = {
				{
					{
						id     = "clienticon",
						widget = awful.widget.clienticon,
					},
					top    = dpi(6),
					bottom = dpi(6),
					left   = dpi(6),
					right  = dpi(6),
					widget = wibox.container.margin,
				},
				widget = wibox.container.background,
				bg = beautiful.transparent,
				create_callback = function(self, c, _, __)
					self:get_children_by_id("clienticon")[1].client = c
				end,
			},
		})
	end

	--- Animated tag list
	--- ~~~~~~~~~~~~~~~~~

	--- Taglist buttons
	local modkey = "Mod4"
	local taglist_buttons = gears.table.join(
		awful.button({}, 1, function(t)
			t:view_only()
		end),
		awful.button({ modkey }, 1, function(t)
			if client.focus then
				client.focus:move_to_tag(t)
			end
		end),
		awful.button({}, 3, awful.tag.viewtoggle),
		awful.button({ modkey }, 3, function(t)
			if client.focus then
				client.focus:toggle_tag(t)
			end
		end),
		awful.button({}, 4, function(t)
			awful.tag.viewnext(t.screen)
		end),
		awful.button({}, 5, function(t)
			awful.tag.viewprev(t.screen)
		end)
	)

	local function tag_list(s)
		local taglist = awful.widget.taglist({
			screen  = s,
			filter  = awful.widget.taglist.filter.all,
			buttons = taglist_buttons,
			style   = {
				shape        = function(cr,w,h) gears.shape.rounded_rect(cr,w,h,dpi(20)) end,
				bg_focus     = "#4a6fa5",
				fg_focus     = "#ffffff",
				bg_occupied  = "#4a6fa514",
				fg_occupied  = "#4a6fa5",
				bg_empty     = beautiful.transparent,
				fg_empty     = "#2a3a5a",
				shape_border_width_focus  = 0,
				shape_border_width        = 1,
				shape_border_color        = "#4a6fa530",
				shape_border_width_empty  = 0,
				bg_empty                  = beautiful.transparent,
			},
			layout  = { layout = wibox.layout.fixed.horizontal, spacing = dpi(4) },
			widget_template = {
				{
					{
						id     = "index_role",
						widget = wibox.widget.textbox,
						align  = "center",
						valign = "center",
					},
					left   = dpi(10),
					right  = dpi(10),
					top    = dpi(4),
					bottom = dpi(4),
					widget = wibox.container.margin,
				},
				id     = "background_role",
				widget = wibox.container.background,
				create_callback = function(self, t, index, _)
					self:get_children_by_id("index_role")[1].markup =
						string.format('<span font="JetBrainsMono Nerd Font Bold 9">%02d</span>', index)
				end,
				update_callback = function(self, t, index, _)
					self:get_children_by_id("index_role")[1].markup =
						string.format('<span font="JetBrainsMono Nerd Font Bold 9">%02d</span>', index)
				end,
			},
		})

		return wibox.widget({
			taglist,
			margins = dpi(5),
			widget  = wibox.container.margin,
		})
	end

	--- Systray
	--- ~~~~~~~
	local function system_tray()
		local mysystray = wibox.widget.systray()
		mysystray.base_size = beautiful.systray_icon_size

		local widget = wibox.widget({
			widget = wibox.container.constraint,
			strategy = "max",
			width = dpi(0),
			{
				widget = wibox.container.margin,
				margins = dpi(10),
				mysystray,
			},
		})

		local system_tray_animation = animation:new({
			easing = animation.easing.linear,
			duration = 0.125,
			update = function(self, pos)
				widget.width = pos
			end,
		})

		local arrow = wbutton.text.state({
			text_normal_bg = beautiful.accent,
			normal_bg = beautiful.wibar_bg,
			font = beautiful.icon_font .. "Round ",
			size = 18,
			text = "",
			on_turn_on = function(self)
				system_tray_animation:set(400)
				self:set_text("")
			end,
			on_turn_off = function(self)
				system_tray_animation:set(0)
				self:set_text("")
			end,
		})

		return wibox.widget({
			layout = wibox.layout.fixed.horizontal,
			arrow,
			widget,
		})
	end

	--- Notif panel
	--- ~~~~~~~~~~~
	local function notif_panel()
		local icon = wibox.widget({
			markup = helpers.ui.colorize_text("", beautiful.accent),
			align = "center",
			valign = "center",
			font = beautiful.icon_font .. "Round 18",
			widget = wibox.widget.textbox,
		})

		local widget = wbutton.elevated.state({
			child = icon,
			normal_bg = beautiful.wibar_bg,
			on_release = function()
				awesome.emit_signal("notification_panel::toggle", s)
			end,
		})

		return widget
	end

	--- Layoutbox
	--- ~~~~~~~~~
	local function layoutbox()
		local layoutbox_buttons = gears.table.join(
			--- Left click
			awful.button({}, 1, function(c)
				awful.layout.inc(1)
			end),

			--- Right click
			awful.button({}, 3, function(c)
				awful.layout.inc(-1)
			end),

			--- Scrolling
			awful.button({}, 4, function()
				awful.layout.inc(-1)
			end),
			awful.button({}, 5, function()
				awful.layout.inc(1)
			end)
		)

		s.mylayoutbox = awful.widget.layoutbox()
		s.mylayoutbox:buttons(layoutbox_buttons)

		local widget = wbutton.elevated.state({
			child = s.mylayoutbox,
			normal_bg = beautiful.wibar_bg,
		})

		return widget
	end

	--- Create the top_panel
	--- ~~~~~~~~~~~~~~~~~~~~~~~
	s.top_panel = awful.popup({
		screen = s,
		type = "dock",
		maximum_height = beautiful.wibar_height + dpi(16),
		minimum_width  = s.geometry.width * 0.5,
		maximum_width  = s.geometry.width * 0.5,
		placement = function(c) awful.placement.top(c) c.x = s.geometry.x + (s.geometry.width - c.width) / 2 end,
		bg = beautiful.transparent,
		widget = {
			{
				{
					{
						layout = wibox.layout.align.horizontal,
						expand = "none",
						{
							s.clock,
							{
								{
									markup = '<span font="Sans 20" foreground="#c0392b">⏻</span>',
									align  = "center",
									valign = "center",
									widget = wibox.widget.textbox,
								},
								buttons = gears.table.join(
									awful.button({}, 1, function() power_menu(s) end)
								),
								top = dpi(2), bottom = dpi(2),
								left = dpi(8), right = dpi(2),
								widget = wibox.container.margin,
							},
							layout = wibox.layout.fixed.horizontal,
						},
						{
							tag_list(s),
							task_list(s),
							wbutton.elevated.state({
								child = wibox.widget({
									markup = '<span font="JetBrainsMono Nerd Font 14" foreground="' .. beautiful.accent .. '">󰇘</span>',
									align  = "center",
									valign = "center",
									widget = wibox.widget.textbox,
								}),
								normal_bg = beautiful.wibar_bg,
								on_release = function()
									awesome.emit_signal("central_panel::toggle", s)
								end,
							}),
							layout = wibox.layout.fixed.horizontal,
						},
						{
							cpu_spark,
							system_tray(),
							s.battery,
							s.network,
							notif_panel(),
							layoutbox(),
							layout = wibox.layout.fixed.horizontal,
						},
					},
					left  = dpi(10),
					right = dpi(10),
					widget = wibox.container.margin,
				},
				bg     = beautiful.wibar_bg,
				shape  = function(cr,w,h) gears.shape.rounded_rect(cr,w,h,dpi(16)) end,
				widget = wibox.container.background,
			},
			top    = dpi(8),
			left   = dpi(8),
			right  = dpi(8),
			widget = wibox.container.margin,
		},
	})

	s.top_panel:struts({
		top = beautiful.wibar_height + dpi(32),
		bottom = dpi(8),
	})

	--- Remove top_panel on full screen
	local function remove_top_panel(c)
		if c.fullscreen or c.maximized then
			c.screen.top_panel.visible = false
		else
			c.screen.top_panel.visible = true
		end
	end

	--- Remove top_panel on full screen
	local function add_top_panel(c)
		if c.fullscreen or c.maximized then
			c.screen.top_panel.visible = true
		end
	end

	--- Hide bar when a splash widget is visible
	awesome.connect_signal("widgets::splash::visibility", function(vis)
		screen.primary.top_panel.visible = not vis
	end)

	client.connect_signal("property::fullscreen", remove_top_panel)
	client.connect_signal("request::unmanage", add_top_panel)
end
