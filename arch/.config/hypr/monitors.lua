-- Scale, resolution and arrangement are set from the monitor panel in the top
-- bar, as are refresh rate and rotation, and saved for each monitor in
-- ~/.local/state/omarchy/monitors/settings. This file is for what the panel
-- doesn't cover, and it loads after Omarchy's defaults. A choice made in the
-- panel still wins for that monitor, unless the panel's choices are switched
-- off below.
--
-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

-- Ignore the monitor panel's saved choices, so this file alone sets every
-- monitor, such as to keep the same setup in your dotfiles across machines.
-- The panel's changes then last only until Hyprland reloads. With the panel
-- off, match a monitor by its description rather than the port it's in:
-- hl.monitor({ output = "desc:Dell Inc. DELL U2723QE", mode = "preferred", position = "auto", scale = 1.5 })
-- omarchy_monitor_panel_settings = false

-- Scale every monitor without a choice of its own (Omarchy picks "auto").
-- hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1.6 })

-- GTK and XWayland scale, a whole number (Omarchy sets 2 until a scale is
-- chosen in the panel, then follows the lowest monitor scale).
-- hl.env("GDK_SCALE", "1")

-- Keep a monitor off, such as the phantom output an Apple 6K XDR can show.
-- hl.monitor({ output = "DP-3", disabled = true })

-- Run a mode the panel doesn't offer: a resolution below 1080p or of another
-- shape, a fast rate at a resolution other than the current one, or a scale
-- outside its presets.
-- hl.monitor({ output = "DP-2", mode = "2560x1440@144", position = "auto", scale = 1.5 })

-- 10-bit color.
-- hl.monitor({ output = "DP-2", mode = "preferred", position = "auto", scale = 1, bitdepth = 10 })

-- Variable refresh rate (0 = off, 1 = always, 2 = fullscreen only, 3 = fullscreen games/video).
-- hl.config({ misc = { vrr = 2 } })

-- Kept from your earlier monitors.lua, which is saved as monitors.lua.bak.1797494851.
-- Match displays by description (make/model) rather than port (e.g. HDMI-A-1),
-- so rules follow the physical monitor across machines and cabling. Find a
-- display's description with: hyprctl monitors all
--
hl.env("GDK_SCALE", "3")

-- Generic fallback so machines without the displays listed below still get a
-- sane setup. Keep this first; the specific desc: rules below override it.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 3 })

-- LG 4K TV — 2x scale, 4K@120 over native HDMI 2.1 FRL (kernel >= 7.2 +
-- amdgpu.dcfeaturemask=0x402 in /etc/default/limine — see
-- docs/monitor-4k120-hdr-amd.md). Note: VRR does not work while FRL is
-- enabled; to revert, set mode back to 3840x2160@60 and drop the boot flag.
--
-- Desktop stays SDR by choice (hyprwm/Hyprland#9716 — grey OLED blacks — is
-- closed upstream, so desktop HDR is viable if ever wanted). HDR stays
-- per-game via gamescope:
--   gamescope -f --hdr-enabled -- %command%      (add DXVK_HDR=1 for DX games)
hl.monitor({ output = "desc:LG Electronics LG TV", mode = "3840x2160@120", position = "auto", scale = 2 })

-- Straight 1x setup for low-resolution displays like 1080p or 1440p
-- Or for ultrawide monitors like 34" 3440x1440 or 49" 5120x1440

-- Example for Framework 13 w/ 6K XDR Apple display

-- Disable the second ghost monitor on an Apple 6K XDR over Thunderbolt
