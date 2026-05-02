local awful   = require("awful")
local wibox   = require("wibox")
local gears   = require("gears")
local beautiful = require("beautiful")
local xresources = require("beautiful.xresources")
local dpi = xresources.apply_dpi

local history  = {}
local max_pts  = 12
local prev_idle, prev_total = 0, 0

local function read_cpu(cb)
    local f = io.open("/proc/stat", "r")
    if not f then cb(0) return end
    local line = f:read("*l"); f:close()
    local v = {}
    for n in line:gmatch("%d+") do table.insert(v, tonumber(n)) end
    local idle  = v[4]
    local total = 0
    for _, x in ipairs(v) do total = total + x end
    local pct = total - prev_total > 0
        and math.floor((1 - (idle - prev_idle)/(total - prev_total)) * 100 + 0.5) or 0
    prev_idle, prev_total = idle, total
    cb(pct)
end

local spark = wibox.widget.base.make_widget()
spark.fit  = function(_, _, _, h) return dpi(56), h end
spark.draw = function(_, _, cr, w, h)
    if #history == 0 then return end
    local bw  = dpi(3)
    local gap = dpi(2)
    local acc = beautiful.color4 or "#4a6fa5"
    local r = tonumber("0x"..acc:sub(2,3))/255
    local g = tonumber("0x"..acc:sub(4,5))/255
    local b = tonumber("0x"..acc:sub(6,7))/255
    for i, val in ipairs(history) do
        local bh = math.max(dpi(2), math.floor(h * val / 100))
        cr:set_source_rgba(r, g, b, 0.35 + val/100*0.65)
        cr:rectangle((i-1)*(bw+gap), h-bh, bw, bh)
        cr:fill()
    end
end

gears.timer({ timeout=2, call_now=true, autostart=true, callback=function()
    read_cpu(function(v)
        table.insert(history, v)
        if #history > max_pts then table.remove(history, 1) end
        spark:emit_signal("widget::redraw_needed")
    end)
end })

spark:buttons(gears.table.join(
    awful.button({}, 1, function()
        awful.spawn("kitty --title=\'System Monitor\' btop")
    end)
))

return wibox.widget({
    { spark, top=dpi(9), bottom=dpi(9), left=dpi(4), right=dpi(4), widget=wibox.container.margin },
    forced_width=dpi(64),
    widget=wibox.container.constraint,
})
