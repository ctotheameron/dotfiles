-- Rex config — read by the Rex server on this machine.
-- Docs: https://www.superlogical.com/rex/docs/customize/config
--
-- Trial setup, side by side with tmux: nothing here changes how tmux, sesh
-- (outside Rex) or Ghostty behave. Rex doesn't watch this file; apply edits
-- with:  rex config check && rex config reload
--
-- One-time: sesh needs Rex Settings → General → Remote Control turned on,
-- otherwise it creates sessions but can't switch the app to them.

local home = os.getenv("HOME")

-- Rex runs actions with a bare environment (no shell PATH), so resolve
-- binaries up front. Covers Homebrew on macOS and pacman on Arch.
local function first_existing(paths)
  for _, p in ipairs(paths) do
    local f = io.open(p, "r")
    if f then
      f:close()
      return p
    end
  end
end

-- Run commands on the machine that owns the session, not where this config
-- runs. The Mac app runs these actions from the Mac's config even for a
-- session on another Rex server (pomme), so tools are found through /bin/sh
-- with a PATH covering Homebrew (macOS) and pacman (Arch) on that machine.
local host_path = "/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$HOME/go/bin:$PATH"

-- argv that runs sh `script` on the session's host, with ... as "$@".
local function host_sh(script, ...)
  return { "/bin/sh", "-c", "PATH=" .. host_path .. "; " .. script, "sh", ... }
end

-- ── sesh ───────────────────────────────────────────────────────────────────
-- sesh drives Rex natively (multiplexer = "auto" picks Rex inside a Rex pane).
-- Adapted from the sesh README's "Picker popup and keybindings" section.
--
-- Everything runs in floating panes: a pane always runs on the machine that
-- owns the session, whereas rex.exec runs where this config runs (and
-- rex.exec.session isn't available to config actions).

-- Run sh `script` (with ... as "$@") in a floating pane on the session's
-- host; the pane closes when it exits. SESH_REX_CLIENT tells sesh which app
-- to switch.
-- bounds = { x, y, width, height } as fractions of the window.
local function popup_sh(ctx, script, bounds, ...)
  local ok, err = rex.session.new_layer({
    bounds = bounds,
    focus = true,
    layout = rex.layout.block({
      flavor = "com.superlogical.terminal.shell",
      options = {
        command = host_sh('export SESH_REX_CLIENT="$1"; shift; ' .. script, ctx.client_id or "", ...),
        shell = "none", -- start directly, skipping login-shell startup
      },
    }),
  })
  if ok == nil then
    error(err, 0)
  end
end

-- A small centred popup for quick commands; on failure it shows the error for
-- a moment before closing.
local QUICK = { 0.3, 0.42, 0.4, 0.16 }

-- Run `sesh ...` (the action's args) for the focused pane: REX_BLOCK tells
-- sesh which pane it acts for.
local function quick_sesh(ctx, ...)
  popup_sh(ctx, 'export REX_BLOCK="$1"; shift; sesh "$@" || sleep 2', QUICK, ctx.block_id or "", ...)
end

rex.action({
  name = "sesh_pick",
  title = "Sesh Picker",
  category = "Sessions",
  run = function(ctx)
    -- The same fzf picker as tmux's M-j (preview, ctrl-a/t/g/x/f reloads,
    -- ctrl-d kill), sized like its 80% x 60% popup.
    popup_sh(ctx, 'exec bash "$HOME/.config/sesh/sesh-fzf"', { 0.1, 0.2, 0.8, 0.6 })
  end,
})

rex.action({
  name = "sesh_url",
  title = "Sesh Open URLs",
  category = "Sessions",
  run = function(ctx)
    popup_sh(ctx, [[
      export REX_BLOCK="$1"
      if [ -z "$(sesh url --list)" ]; then echo "No URLs in this pane"; sleep 1.5; exit 0; fi
      exec sesh url]], { 0.25, 0.1, 0.5, 0.8 }, ctx.block_id or "")
  end,
})

rex.action({
  name = "sesh_last",
  title = "Sesh Last Session",
  category = "Sessions",
  run = function(ctx)
    quick_sesh(ctx, "last")
  end,
})

-- ⌘J: session picker (running sessions + zoxide dirs; picking a dir creates
-- a session there and runs sesh-startup / the project's .sesh layout).
-- Same key as the tmux setup, where Ghostty turns ⌘J into Alt-j.
rex.bind("cmd+j", "sesh_pick")
-- ⌘L: jump back to the previous session (tmux: prefix+L).
rex.bind("cmd+l", "sesh_last")
-- ⌘O: pick a URL from this pane and open it (tmux: tmux-fzf-url).
rex.bind("cmd+o", "sesh_url")

-- ── Neovim navigation ──────────────────────────────────────────────────────
-- Ctrl-h/j/k/l move between Rex panes, but pass through to Neovim when it's
-- the pane's foreground program; Neovim hands focus back at its split edge.
-- Rex side of baggiponte/rex-navigator.nvim (Neovim side lives in
-- nvim/lua/plugins/tmux-navigator.lua), loaded from lazy.nvim's checkout.
do
  local data = os.getenv("XDG_DATA_HOME") or (home .. "/.local/share")
  local plugin = data .. "/nvim/lazy/rex-navigator.nvim"
  local ok, err = pcall(function()
    dofile(plugin .. "/rex/navigator.lua").setup()
  end)
  if not ok then
    rex.log("warn", "rex-navigator not loaded: " .. tostring(err))
  end
end

-- ── Tools in tabs and splits (ports of tmux.conf bindings) ─────────────────
local TERMINAL = "com.superlogical.terminal"
local SHELL = "com.superlogical.terminal.shell"

-- Working directory of the program in the focused pane (nil if unknown, so
-- Rex uses its default on whichever machine owns the session).
local function pane_cwd(ctx)
  local p = ctx.block_id and rex.block.call(TERMINAL, "process", { block_id = ctx.block_id })
  return p and p.foreground and p.foreground.cwd or nil
end

-- Focus this session's tab labelled `label`, or open it running `command`
-- in the focused pane's directory (tmux: new-window -S -n label command).
-- The tab closes when the command exits.
local function focus_or_open_tab(ctx, label, command)
  local view = rex.session.view()
  for _, w in ipairs((view and view.windows) or {}) do
    if w.label == label then
      rex.session.focus_window({ window_id = w.window_id })
      return
    end
  end
  rex.session.new_window({
    window_label = label,
    layout = rex.layout.block({
      flavor = SHELL,
      options = { command = command, cwd = pane_cwd(ctx) },
    }),
  })
end

rex.action({
  name = "open_editor_tab",
  title = "Editor Tab (nvim)",
  category = "Tools",
  run = function(ctx)
    focus_or_open_tab(ctx, "📝", { "nvim" })
  end,
})

rex.action({
  name = "open_lazygit_tab",
  title = "Lazygit Tab",
  category = "Tools",
  run = function(ctx)
    focus_or_open_tab(ctx, "🌳", { "lazygit" })
  end,
})

-- Pick a script from package.json with fzf, then run it in a short split
-- below the pane (tmux: split-window "npm run $(jq … | fzf)").
rex.action({
  name = "npm_script",
  title = "Run npm Script…",
  category = "Tools",
  run = function(ctx)
    popup_sh(ctx, [[
      cd "${2:-.}" 2>/dev/null
      if [ ! -f package.json ]; then echo "No package.json in $PWD"; sleep 1.5; exit 0; fi
      s=$(jq -r '.scripts | keys[]' package.json | fzf --reverse --prompt 'npm run ') || exit 0
      exec rex split -b "$1" --split=below --ratio 25 --cwd "$PWD" -- npm run "$s"]],
      { 0.3, 0.25, 0.4, 0.5 }, ctx.block_id or "", pane_cwd(ctx) or "")
  end,
})

-- Open this pane's whole scrollback in nvim, in a full-size popup over the
-- current tab that closes on :q. A new tab would open behind the one the app
-- shows, and the server would then treat that hidden tab as active.
rex.action({
  name = "scrollback_in_nvim",
  title = "Scrollback in nvim",
  category = "Tools",
  run = function(ctx)
    local ok, err = rex.session.new_layer({
      bounds = { 0.02, 0.02, 0.96, 0.96 },
      focus = true,
      layout = rex.layout.block({
        flavor = SHELL,
        options = {
          command = {
            "sh", "-c",
            "rex capture -b '" .. ctx.block_id .. "' --trim --unwrap"
              .. " | nvim -c 'set buftype=nofile' +",
          },
        },
      }),
    })
    if ok == nil then
      error(err, 0)
    end
  end,
})

-- Open a session at the root of the focused pane's git repo (tmux: prefix+9).
rex.action({
  name = "sesh_root",
  title = "Sesh Root Session",
  category = "Sessions",
  run = function(ctx)
    quick_sesh(ctx, "connect", "--root", pane_cwd(ctx) or ".")
  end,
})

-- Make the Rex app look like the Ghostty config: Catppuccin Mocha, Liga
-- SFMono 16, minimal chrome. Rex keeps these in the app's settings, not this
-- file, so once per machine run from the command palette (⌘⇧P):
--   1. "Import Catppuccin Mocha Theme" (once: each run adds another copy)
--   2. "Apply Dotfiles Appearance"
-- Transparency and blur have no action: install.sh (setup_rex_transparency)
-- writes them into the app's preferences. Tune them live in Settings →
-- Interface → Override Window Appearance.
local appearance = {
  -- theme = Catppuccin Mocha. Rex only accepts light themes for light mode,
  -- so pin the app to dark mode instead (Ghostty shows Mocha regardless).
  { "client.setting.themes.dark.palette", { value = "Catppuccin Mocha" } },
  { "client.setting.interface.appearance.scheme", { value = "dark" } },
  -- Translucent window chrome tinted with the theme's colours
  { "client.setting.interface.appearance.style", { value = "glass" } },
  { "client.setting.interface.appearance.tint", { value = true } },
  -- font-family / font-size
  { "client.setting.terminal.typography.font", { value = "Liga SFMono Nerd Font" } },
  { "client.setting.terminal.typography.size", { value = 16 } },
  -- cursor-style = block
  { "client.setting.terminal.cursor.style", { value = "block" } },
  -- macos-option-as-alt = true (Alt-j etc. reach zsh and nvim)
  { "client.setting.terminal.keyboard.option", { value = "sends_alt" } },
  -- Minimal chrome (macos-titlebar-style = hidden): the tab bar shows only
  -- on hover (⌘⇧[ / ⌘⇧] still switch tabs), and panes have no title headers,
  -- like tmux.
  { "client.setting.interface.toolbar.layout", { value = "above" } },
  { "client.setting.interface.toolbar.auto_hide_toolbar", { value = "on_hover" } },
  { "client.setting.interface.panes.headers", { value = "hidden" } },
  { "client.setting.interface.panes.density", { value = "compact" } },
  -- Don't paint panes with the program's background: with this on, nvim,
  -- lazygit and other full-screen programs turn the pane solid and hide the
  -- window transparency.
  { "client.setting.interface.pane_padding.color", { value = "off" } },
  -- window-padding-y = 10, 0 (Ghostty's default x padding is 2)
  { "client.setting.interface.pane_padding.vertical", { value = 10 } },
  { "client.setting.interface.pane_padding.horizontal", { value = 2 } },
}

-- Catppuccin isn't one of Rex's built-in themes: import the Ghostty theme
-- file kept next to this config (a copy of Ghostty's bundled one).
rex.action({
  name = "import_catppuccin_theme",
  title = "Import Catppuccin Mocha Theme",
  category = "Appearance",
  run = function()
    rex.client.queue("client.theme.import", { path = home .. "/.config/rex/themes/Catppuccin Mocha" })
  end,
})

rex.action({
  name = "dotfiles_appearance",
  title = "Apply Dotfiles Appearance",
  category = "Appearance",
  run = function()
    for _, setting in ipairs(appearance) do
      rex.client.queue(setting[1], setting[2])
    end
  end,
})

-- ── Keys (ports of tmux.conf + Ghostty keybinds) ───────────────────────────
-- ⌘ keys Ghostty used to translate into tmux prefix keys:
-- ⌘Z: zoom the current pane.
rex.bind("cmd+z", "pane.zoom")
-- ⌘⇧[ / ⌘⇧]: previous / next tab.
rex.bind("shift+cmd+[", "client.tab.previous")
rex.bind("shift+cmd+]", "client.tab.next")

-- tmux prefix (ctrl+b) sequences, for muscle memory. ctrl+b now starts a
-- sequence; ctrl+b ctrl+b sends a literal ctrl+b to the pane (e.g. to reach
-- a tmux running inside Rex, such as sidekick's).
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })
-- prefix+E / prefix+g: focus or open the nvim / lazygit tab.
rex.bind("ctrl+b>shift+e", "open_editor_tab")
rex.bind("ctrl+b>g", "open_lazygit_tab")
-- prefix+Y: pick an npm script and run it in a split below.
rex.bind("ctrl+b>shift+y", "npm_script")
-- prefix+[: enter the app's copy mode (vi keys; y copies, q leaves), as in tmux.
rex.bind("ctrl+b>[", "pane.copy_mode.enter")
-- prefix+e: open this pane's scrollback in nvim.
rex.bind("ctrl+b>e", "scrollback_in_nvim")
-- prefix+; / prefix+K: sesh picker (same as ⌘J).
rex.bind("ctrl+b>;", "sesh_pick")
rex.bind("ctrl+b>shift+k", "sesh_pick")
-- prefix+L: last session (same as ⌘L).
rex.bind("ctrl+b>shift+l", "sesh_last")
-- prefix+9: session at the git root of this pane.
rex.bind("ctrl+b>9", "sesh_root")
-- prefix+$ / prefix+,: rename the current session / tab (tmux defaults).
rex.bind("ctrl+b>shift+4", "session.rename")
rex.bind("ctrl+b>,", "client.tab.rename")
-- prefix+Q: close the current session.
rex.bind("ctrl+b>shift+q", "session.close")
-- prefix+B: move the current pane to its own tab.
rex.bind("ctrl+b>shift+b", "pane.move_to_new_tab")
-- prefix+% / prefix+": split right / down.
rex.bind("ctrl+b>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+b>shift+'", "pane.split", { direction = "down" })
-- prefix+c: new tab.
rex.bind("ctrl+b>c", "client.tab.new")
-- prefix+h/j/k/l: focus the pane left / down / up / right.
rex.bind("ctrl+b>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+b>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+b>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+b>l", "pane.focus", { direction = "right" })
-- prefix+z: zoom the current pane.
rex.bind("ctrl+b>z", "pane.zoom")
-- prefix+s: Rex's built-in session picker.
rex.bind("ctrl+b>s", "session.switch")
-- prefix+x: close the current pane.
rex.bind("ctrl+b>x", "pane.close")

-- ⌘K clears the terminal (like Ghostty/iTerm2); Rex's built-in session
-- picker moves from ⌘K to ⌘⇧K.
rex.bind("cmd+k", "com.superlogical.terminal.clear")
rex.bind("shift+cmd+k", "session.switch")
