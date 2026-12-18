-- Personal keybinding overrides. Loaded after Omarchy's defaults, so anything
-- Omarchy already binds well is left alone here and only the differences live
-- in this file. See the current effective bindings with:
--   omarchy menu keybindings --print
--
-- Re-binding a key Omarchy already uses requires hl.unbind() first; each such
-- unbind below notes what it was taking over.

-- --- Applications -----------------------------------------------------------

-- Frees SUPER+/ (monitor scaling up) for ghostty's quick terminal. Ghostty
-- registers it through the GlobalShortcuts portal, which binds the key itself;
-- a compositor bind here would block that registration.
hl.unbind("SUPER + SLASH")

local MAIL_NAME = "iCloud Mail"
local MAIL_URL = "https://www.icloud.com/mail/"

hl.unbind("SUPER + SHIFT + E")
o.bind("SUPER + SHIFT + E", MAIL_NAME, { webapp = MAIL_URL, focus = true })

-- --- Focus: alt + hjkl → movefocus ------------------------------------------

hl.unbind("SUPER + LEFT")
hl.unbind("SUPER + RIGHT")
hl.unbind("SUPER + UP")
hl.unbind("SUPER + DOWN")

o.bind("ALT + H", "Focus left", hl.dsp.focus({ direction = "l" }))
o.bind("ALT + J", "Focus down", hl.dsp.focus({ direction = "d" }))
o.bind("ALT + K", "Focus up", hl.dsp.focus({ direction = "u" }))
o.bind("ALT + L", "Focus right", hl.dsp.focus({ direction = "r" }))

-- --- Swap: shift+alt + hjkl → swapwindow ------------------------------------

hl.unbind("SUPER + SHIFT + LEFT")
hl.unbind("SUPER + SHIFT + RIGHT")
hl.unbind("SUPER + SHIFT + UP")
hl.unbind("SUPER + SHIFT + DOWN")

o.bind("SHIFT + ALT + H", "Swap left", hl.dsp.window.swap({ direction = "l" }))
o.bind("SHIFT + ALT + J", "Swap down", hl.dsp.window.swap({ direction = "d" }))
o.bind("SHIFT + ALT + K", "Swap up", hl.dsp.window.swap({ direction = "u" }))
o.bind("SHIFT + ALT + L", "Swap right", hl.dsp.window.swap({ direction = "r" }))

-- --- Move/warp: shift+ctrl+alt + hjkl → movewindow --------------------------

o.bind("SHIFT + CTRL + ALT + H", "Move window left", hl.dsp.window.move({ direction = "l" }))
o.bind("SHIFT + CTRL + ALT + J", "Move window down", hl.dsp.window.move({ direction = "d" }))
o.bind("SHIFT + CTRL + ALT + K", "Move window up", hl.dsp.window.move({ direction = "u" }))
o.bind("SHIFT + CTRL + ALT + L", "Move window right", hl.dsp.window.move({ direction = "r" }))

-- --- Window state -----------------------------------------------------------

-- SUPER+F is "Full screen" by default; the alt layer takes over as "zoom".
hl.unbind("SUPER + F")
o.bind("ALT + F", "Zoom (maximize)", hl.dsp.window.fullscreen({ mode = "maximized" }))

-- SUPER+T is "Toggle window floating/tiling" by default.
hl.unbind("SUPER + T")
o.bind("ALT + T", "Toggle floating", hl.dsp.window.float({ action = "toggle" }))

-- SUPER+J (togglesplit) stays unbound so ghostty's ⌘J → Alt+j → tmux reaches
-- the sesh picker; split-toggle moves to Alt+E instead.
hl.unbind("SUPER + J")
o.bind("ALT + E", "Toggle split direction", hl.dsp.layout("togglesplit"))

o.bind("ALT + G", "Toggle gaps/padding", "omarchy-hyprland-window-gaps-toggle")
o.bind("SHIFT + ALT + P", "Pop window out (float + pin)", "omarchy-hyprland-window-pop")
o.bind("SHIFT + ALT + code:19", "Balance windows (reset split ratios)", "hypr-balance")

-- --- Workspaces: alt + [1-9] focus, shift+alt + [1-9] move ------------------
-- (code:10-18 = keys 1-9, code:19 = 0 — layout-independent, like omarchy)

for workspace = 1, 10 do
	hl.unbind("SUPER + code:" .. tostring(workspace + 9))
	hl.unbind("SUPER + SHIFT + code:" .. tostring(workspace + 9))
end

for workspace = 1, 9 do
	local key = "code:" .. tostring(workspace + 9)
	o.bind("ALT + " .. key, "Workspace " .. workspace, hl.dsp.focus({ workspace = tostring(workspace) }))
	o.bind(
		"SHIFT + ALT + " .. key,
		"Move window to workspace " .. workspace,
		hl.dsp.window.move({ workspace = tostring(workspace) })
	)
end

o.bind("ALT + code:19", "Recent workspace", hl.dsp.focus({ workspace = "previous" }))

-- --- New/empty workspaces (Hypr workspaces are dynamic) ---------------------

o.bind("ALT + N", "Focus next empty workspace", hl.dsp.focus({ workspace = "empty" }))
o.bind("SHIFT + ALT + N", "Move window to empty workspace", hl.dsp.window.move({ workspace = "empty" }))

-- --- Monitors: shift+ctrl+alt + n/p → move window to monitor ----------------

o.bind("SHIFT + CTRL + ALT + N", "Move window to next monitor", hl.dsp.window.move({ monitor = "+1" }))
o.bind("SHIFT + CTRL + ALT + P", "Move window to previous monitor", hl.dsp.window.move({ monitor = "-1" }))

-- --- Resize: shift+alt + wasd → resizeactive --------------------------------

o.bind("SHIFT + ALT + A", "Resize narrower", hl.dsp.window.resize({ x = -40, y = 0, relative = true }))
o.bind("SHIFT + ALT + D", "Resize wider", hl.dsp.window.resize({ x = 40, y = 0, relative = true }))
o.bind("SHIFT + ALT + W", "Resize shorter", hl.dsp.window.resize({ x = 0, y = -40, relative = true }))
o.bind("SHIFT + ALT + S", "Resize taller", hl.dsp.window.resize({ x = 0, y = 40, relative = true }))

-- --- Bar: shift+alt + space → toggle the top bar ----------------------------
-- Stock quattro puts this on SUPER+SHIFT+SPACE, which stays bound too.

o.bind_toggle("SHIFT + ALT + SPACE", "Toggle top bar", "bar")

-- Logitech MX Keys
-- o.bind("SUPER + SHIFT + S", nil, "omarchy-capture-screenshot")      -- Print Screen Button
-- o.bind("SUPER + H", nil, "voxtype record toggle")                   -- Dictation Button
-- o.bind("SUPER + PERIOD", nil, "omarchy-shell shell toggle omarchy.emojis") -- Emoji Button

-- Dictation keys from before Alt + Space and Right Alt became the defaults.
-- Remove these lines to give the keys back to applications.
if o.dictation_installed and o.dictation_installed() then
  o.rebind("SUPER + CTRL + X", "Toggle dictation", "omarchy-dictation toggle")
  o.bind_hold("F9", "Start dictation (push-to-talk)", "omarchy-dictation start", "Stop dictation (push-to-talk)", "omarchy-dictation stop")
end
