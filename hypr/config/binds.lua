local mainMod = "SUPER"
local noctCall = "noctalia msg "
local launchPrefix = "uwsm app -- " -- if you are not using UWSM, make this empty (e.g. "")

-- Every bind has a description: the SUPER + K cheatsheet shows it.
-- "-- N. Name" comments set the cheatsheet's section for the binds below them.

-- AZERTY fix: the number-row keys emit symbols (& é " ' ...) without Shift, so
-- binding to the digit characters fails. Bind by physical keycode instead.
-- Digit d -> evdev keycode: 1..9 => 10..18, 0 => 19
local function digitCode(d)
    return "code:" .. (d == 0 and 19 or (9 + d))
end

---------------------------
---- WINDOW MANAGEMENT ----
---------------------------
-- 1. Windows

-- Window manipulation
hl.bind(mainMod .. " + Q",           hl.dsp.window.close(),                     { description = "Close window" })
hl.bind(mainMod .. " + ALT + Space", hl.dsp.window.float({ action = "toggle" }), { description = "Toggle floating" })
hl.bind(mainMod .. " + D",           hl.dsp.window.fullscreen({ mode = 1 }),    { description = "Maximize (keep gaps and bar)" })
hl.bind(mainMod .. " + F",           hl.dsp.window.fullscreen(),                { description = "Fullscreen" })
hl.bind(mainMod .. " + J",           hl.dsp.layout("togglesplit"),              { description = "Toggle split direction" })

-- Change focus
hl.bind(mainMod .. " + CONTROL + Left",  hl.dsp.focus({ direction = "left" }),  { description = "Focus window left" })
hl.bind(mainMod .. " + CONTROL + Right", hl.dsp.focus({ direction = "right" }), { description = "Focus window right" })
hl.bind(mainMod .. " + CONTROL + Up",    hl.dsp.focus({ direction = "up" }),    { description = "Focus window up" })
hl.bind(mainMod .. " + CONTROL + Down",  hl.dsp.focus({ direction = "down" }),  { description = "Focus window down" })
hl.bind("ALT + Tab",                     hl.dsp.window.cycle_next(),            { description = "Cycle to next window" })
hl.bind(mainMod .. " + Tab",             hl.dsp.exec_cmd(noctCall .. "window-switcher"), { description = "Window switcher" })

-- Move active window around workspaces & monitors
hl.bind(mainMod .. " + CONTROL + SHIFT + Up",               hl.dsp.window.move({ direction = "u" }),      { description = "Move window up" })
hl.bind(mainMod .. " + CONTROL + SHIFT + Right",            hl.dsp.window.move({ direction = "r" }),      { description = "Move window right" })
hl.bind(mainMod .. " + CONTROL + SHIFT + Left",             hl.dsp.window.move({ direction = "l" }),      { description = "Move window left" })
hl.bind(mainMod .. " + CONTROL + SHIFT + Down",             hl.dsp.window.move({ direction = "d" }),      { description = "Move window down" })
hl.bind(mainMod .. " + CONTROL + SHIFT + " .. digitCode(1), hl.dsp.window.move({ monitor = MONITOR1 }),   { description = "Move window to monitor 1" })
hl.bind(mainMod .. " + CONTROL + SHIFT + " .. digitCode(2), hl.dsp.window.move({ monitor = MONITOR2 }),   { description = "Move window to monitor 2" })
hl.bind(mainMod .. " + CONTROL + SHIFT + " .. digitCode(3), hl.dsp.window.move({ monitor = MONITOR3 }),   { description = "Move window to monitor 3" })
hl.bind(mainMod .. " + SHIFT + mouse_up",                   hl.dsp.window.move({ workspace = "m+1" }),    { description = "Move window to next workspace" })
hl.bind(mainMod .. " + SHIFT + mouse_down",                 hl.dsp.window.move({ workspace = "m-1" }),    { description = "Move window to previous workspace" })
hl.bind(mainMod .. " + SHIFT + Right",                      hl.dsp.window.move({ workspace = "m+1" }),    { description = "Move window to next workspace" })
hl.bind(mainMod .. " + SHIFT + Left",                       hl.dsp.window.move({ workspace = "m-1" }),    { description = "Move window to previous workspace" })
hl.bind(mainMod .. " + CONTROL + SHIFT + mouse_up",         hl.dsp.window.move({ workspace = "m-1" }),    { description = "Move window to previous workspace" })
hl.bind(mainMod .. " + CONTROL + SHIFT + mouse_down",       hl.dsp.window.move({ workspace = "m+1" }),    { description = "Move window to next workspace" })
for i = 1, NUM_WPM do
    local key = i % 10
    hl.bind(mainMod .. " + SHIFT + " .. digitCode(key), hl.dsp.window.move({ workspace = "m~" .. i }),
        { description = "Move window to workspace " .. i })
end
for i = 1, NUM_WPM do
    local key = i % 10
    hl.bind(mainMod .. " + SHIFT + ALT + " .. digitCode(key), hl.dsp.window.move({ workspace = "m~" .. i, follow = false }),
        { description = "Send window to workspace " .. i .. " (stay here)" })
end

-- Move & Resize with mouse
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { description = "Drag window" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { description = "Resize window with mouse" })

-- Zoom
local function zoomfunction(value)
    local zoomvalue = hl.get_config("cursor:zoom_factor")
    if (zoomvalue + value) > 3.0 then
        hl.config({ cursor = { zoom_factor = 3.0 } })
    elseif (zoomvalue + value) < 1.0 then
        hl.config({ cursor = { zoom_factor = 1.0 } })
    else
        hl.config({ cursor = { zoom_factor = zoomvalue + value } })
    end
end
--# Zoom with keypad (SUPER =/- resize, see below)
hl.bind(mainMod .. " + code:82", function() zoomfunction(-0.3) end, { repeating = true, description = "Zoom out (keypad -)" })
hl.bind(mainMod .. " + code:86", function() zoomfunction(0.3) end,  { repeating = true, description = "Zoom in (keypad +)" })

-- Resize active window: =/- = width, SHIFT adds height. CTRL small, none medium, ALT big.
local resizeSteps = { [""] = 60, ["CONTROL + "] = 20, ["ALT + "] = 150 }
local resizeSize = { [""] = "", ["CONTROL + "] = " (small step)", ["ALT + "] = " (big step)" }
for mod, step in pairs(resizeSteps) do
    local base = mainMod .. " + " .. mod
    local size = resizeSize[mod]
    hl.bind(base .. "equal",         hl.dsp.window.resize({ x = step,  y = 0, relative = true }), { repeating = true, description = "Wider" .. size })
    hl.bind(base .. "Minus",         hl.dsp.window.resize({ x = -step, y = 0, relative = true }), { repeating = true, description = "Narrower" .. size })
    hl.bind(base .. "SHIFT + equal", hl.dsp.window.resize({ x = 0, y = step,  relative = true }), { repeating = true, description = "Taller" .. size })
    hl.bind(base .. "SHIFT + Minus", hl.dsp.window.resize({ x = 0, y = -step, relative = true }), { repeating = true, description = "Shorter" .. size })
end


------------------
---- LAUNCHER ----
------------------
-- 2. Apps & panels

hl.bind(mainMod .. " + Return",         hl.dsp.exec_cmd(launchPrefix .. TERMINAL),                { description = "Terminal" })
hl.bind(mainMod .. " + E",              hl.dsp.exec_cmd(launchPrefix .. FILE_MANAGER),            { description = "File manager" })
hl.bind(mainMod .. " + T",              hl.dsp.exec_cmd(launchPrefix .. EDITOR),                  { description = "Text editor" })
hl.bind(mainMod .. " + C",              hl.dsp.exec_cmd(launchPrefix .. CALCULATOR),              { description = "Calculator" })
hl.bind("XF86Calculator",               hl.dsp.exec_cmd(launchPrefix .. CALCULATOR),              { description = "Calculator" })
hl.bind(mainMod .. " + W",              hl.dsp.exec_cmd(launchPrefix .. BROWSER),                 { description = "Browser" })
hl.bind("CONTROL + SHIFT + Escape",     hl.dsp.exec_cmd(launchPrefix .. TERMINAL .. " -e btop"),  { description = "System monitor (btop)" })
hl.bind(mainMod .. " + Z",              hl.dsp.exec_cmd(noctCall .. "settings-toggle"),           { description = "Noctalia settings" })
hl.bind(mainMod .. " + X",              hl.dsp.exec_cmd(noctCall .. "panel-toggle control-center"), { description = "Control center" })
hl.bind(mainMod .. " + Space",          hl.dsp.exec_cmd(noctCall .. "panel-toggle launcher"),     { description = "App launcher" })
hl.bind(mainMod .. " + SHIFT + Space",  hl.dsp.exec_cmd(noctCall .. "panel-toggle launcher /win"), { description = "Search open windows" })
hl.bind(mainMod .. " + period",         hl.dsp.exec_cmd(noctCall .. "panel-toggle launcher /emo"), { description = "Emoji picker" })
hl.bind(mainMod .. " + L",              hl.dsp.exec_cmd(noctCall .. "session lock"),              { description = "Lock screen" })
hl.bind(mainMod .. " + ALT + C",        hl.dsp.exec_cmd(noctCall .. "panel-toggle session"),      { description = "Power menu" })
hl.bind(mainMod .. " + Escape",         hl.dsp.exec_cmd(noctCall .. "panel-toggle session"),      { description = "Power menu" })

---------------------------
---- HARDWARE CONTROLS ----
---------------------------
-- 3. Media & hardware

-- Audio
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(noctCall .. "volume-up"),   { locked = true, repeating = true, description = "Volume up" })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(noctCall .. "volume-down"), { locked = true, repeating = true, description = "Volume down" })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd(noctCall .. "volume-mute"), { locked = true, description = "Mute speakers" })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd(noctCall .. "mic-mute"),    { locked = true, description = "Mute microphone" })

-- Media
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd(noctCall .. "media toggle"),   { locked = true, description = "Play / pause" })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd(noctCall .. "media toggle"),   { locked = true, description = "Play / pause" })
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd(noctCall .. "media next"),     { locked = true, description = "Next track" })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd(noctCall .. "media previous"), { locked = true, description = "Previous track" })

-- CTRL+SUPER+ALT: , . / = prev / play-pause / next, - = = volume down / up
-- Keycodes so they work on the Arabic layout too.
local mediaMod = "CONTROL + " .. mainMod .. " + ALT + "
hl.bind(mediaMod .. "code:59", hl.dsp.exec_cmd(noctCall .. "media previous"), { locked = true, description = "Previous track (60% keyboard)" })
hl.bind(mediaMod .. "code:60", hl.dsp.exec_cmd(noctCall .. "media toggle"),   { locked = true, description = "Play / pause (60% keyboard)" })
hl.bind(mediaMod .. "code:61", hl.dsp.exec_cmd(noctCall .. "media next"),     { locked = true, description = "Next track (60% keyboard)" })
hl.bind(mediaMod .. "code:20", hl.dsp.exec_cmd(noctCall .. "volume-down"),    { locked = true, repeating = true, description = "Volume down (60% keyboard)" })
hl.bind(mediaMod .. "code:21", hl.dsp.exec_cmd(noctCall .. "volume-up"),      { locked = true, repeating = true, description = "Volume up (60% keyboard)" })

-- Brightness
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(noctCall .. "brightness-up"),   { locked = true, repeating = true, description = "Brightness up" })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(noctCall .. "brightness-down"), { locked = true, repeating = true, description = "Brightness down" })

-------------------
---- UTILITIES ----
-------------------
-- 4. Tools

-- Screen Capture
hl.bind(mainMod .. " + P",     hl.dsp.exec_cmd("hyprpicker -a -n"),                    { description = "Color picker (copies hex)" })
hl.bind("Print",               hl.dsp.exec_cmd(noctCall .. "screenshot-region"),       { description = "Screenshot a region" })
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd(noctCall .. "screenshot-fullscreen"),   { description = "Screenshot full screen" })

-- Theming and Wallpaper
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(noctCall .. "panel-toggle wallpaper"), { description = "Wallpaper picker" })

-- Clipboard
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd(noctCall .. "panel-toggle clipboard"), { description = "Clipboard history" })

-- Notifications
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd(noctCall .. "panel-toggle control-center notifications"), { description = "Notifications" })
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd(noctCall .. "notification-clear-active"),                 { description = "Dismiss notification" })

-- cheatsheet plugin
hl.bind(mainMod .. " + K", hl.dsp.exec_cmd(noctCall .. "panel-toggle kenn/keybind-cheatsheet:cheatsheet"), { description = "Keybind cheatsheet" })

hl.bind(mainMod .. " + CONTROL + Space", hl.dsp.exec_cmd(noctCall .. "panel-toggle nightwatch75/file-search:panel"), { description = "Search files" })

-------------------------------
---- WORKSPACES & MONITORS ----
-------------------------------
-- 5. Workspaces & monitors

-- Focus on monitors
hl.bind(mainMod .. " + CONTROL + " .. digitCode(1), hl.dsp.focus({ monitor = MONITOR1 }), { description = "Focus monitor 1" })
hl.bind(mainMod .. " + CONTROL + " .. digitCode(2), hl.dsp.focus({ monitor = MONITOR2 }), { description = "Focus monitor 2" })
hl.bind(mainMod .. " + CONTROL + " .. digitCode(3), hl.dsp.focus({ monitor = MONITOR3 }), { description = "Focus monitor 3" })

-- Focus on workspace number
-- Absolute
for i = 1, NUM_WPM do
    local key = i % 10
    hl.bind(mainMod .. " + ALT + " .. digitCode(key), hl.dsp.focus({ workspace = i }),
        { description = "Go to global workspace " .. i })
end
-- Relative
for i = 1, NUM_WPM do
    local key = i % 10
    hl.bind(mainMod .. " + " .. digitCode(key), hl.dsp.focus({ workspace = "m~" .. i }),
        { description = "Go to workspace " .. i })
end

-- Move to adjacent workspaces and next empty on a given monitor
hl.bind(mainMod .. " + Right", hl.dsp.focus({ workspace = "m+1" }),    { description = "Next workspace" })
hl.bind(mainMod .. " + Left",  hl.dsp.focus({ workspace = "m-1" }),    { description = "Previous workspace" })
hl.bind(mainMod .. " + Down",  hl.dsp.focus({ workspace = "emptym" }), { description = "First empty workspace" })

-- Scroll through existing workspaces & monitors
hl.bind(mainMod .. " + mouse_down",           hl.dsp.focus({ workspace = "m-1" }), { description = "Previous workspace" })
hl.bind(mainMod .. " + mouse_up",             hl.dsp.focus({ workspace = "m+1" }), { description = "Next workspace" })
hl.bind(mainMod .. " + CONTROL + mouse_up",   hl.dsp.focus({ workspace = "m-1" }), { description = "Previous workspace" })
hl.bind(mainMod .. " + CONTROL + mouse_down", hl.dsp.focus({ workspace = "m+1" }), { description = "Next workspace" })

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special" }), { description = "Move window to scratchpad" })
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special(),             { description = "Show / hide scratchpad" })


-----------------------------------------
---- 60% KEYBOARD (no Fn / no arrows) ----
-----------------------------------------
-- 6. 60% keyboard (no Fn)
-- The 60% needs Fn for arrows, and Fn + Super can't be pressed together.
-- So these copy the arrow binds onto keys that need no Fn.
-- Bound by keycode so they also work on the Arabic layout.
local kBracketL, kBracketR = "code:34", "code:35" -- [ ]
local kH, kJ, kK, kL = "code:43", "code:44", "code:45", "code:46"

-- Workspace: SUPER + [ = previous, SUPER + ] = next (same as SUPER + Left/Right)
hl.bind(mainMod .. " + " .. kBracketL, hl.dsp.focus({ workspace = "m-1" }), { description = "Previous workspace" })
hl.bind(mainMod .. " + " .. kBracketR, hl.dsp.focus({ workspace = "m+1" }), { description = "Next workspace" })

-- Move window to workspace: SUPER + SHIFT + [ = previous, ] = next (you follow it)
hl.bind(mainMod .. " + SHIFT + " .. kBracketL, hl.dsp.window.move({ workspace = "m-1" }), { description = "Move window to previous workspace" })
hl.bind(mainMod .. " + SHIFT + " .. kBracketR, hl.dsp.window.move({ workspace = "m+1" }), { description = "Move window to next workspace" })

-- Swap window with its neighbour: SUPER + SHIFT + H/J/K/L = left/down/up/right
hl.bind(mainMod .. " + SHIFT + " .. kH, hl.dsp.window.swap({ direction = "l" }), { description = "Swap window left" })
hl.bind(mainMod .. " + SHIFT + " .. kJ, hl.dsp.window.swap({ direction = "d" }), { description = "Swap window down" })
hl.bind(mainMod .. " + SHIFT + " .. kK, hl.dsp.window.swap({ direction = "u" }), { description = "Swap window up" })
hl.bind(mainMod .. " + SHIFT + " .. kL, hl.dsp.window.swap({ direction = "r" }), { description = "Swap window right" })

-- Swap with next/previous window in the workspace: SUPER + ALT + ] / [
hl.bind(mainMod .. " + ALT + " .. kBracketR, hl.dsp.window.swap({ next = true }), { description = "Swap with next window" })
hl.bind(mainMod .. " + ALT + " .. kBracketL, hl.dsp.window.swap({ prev = true }), { description = "Swap with previous window" })

-- Change focus: SUPER + ALT + H/J/K/L = left/down/up/right (same as SUPER + CTRL + arrows)
hl.bind(mainMod .. " + ALT + " .. kH, hl.dsp.focus({ direction = "left" }),  { description = "Focus window left" })
hl.bind(mainMod .. " + ALT + " .. kJ, hl.dsp.focus({ direction = "down" }),  { description = "Focus window down" })
hl.bind(mainMod .. " + ALT + " .. kK, hl.dsp.focus({ direction = "up" }),    { description = "Focus window up" })
hl.bind(mainMod .. " + ALT + " .. kL, hl.dsp.focus({ direction = "right" }), { description = "Focus window right" })
