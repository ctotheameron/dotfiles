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

local sesh = first_existing({
  "/opt/homebrew/bin/sesh",
  "/usr/local/bin/sesh",
  "/usr/bin/sesh",
  home .. "/go/bin/sesh",
}) or "sesh"

local path_dirs = { "/opt/homebrew/bin", "/usr/local/bin", "/usr/bin", "/bin" }
if os.getenv("REX_BIN_DIR") then
  table.insert(path_dirs, os.getenv("REX_BIN_DIR"))
end
local path = table.concat(path_dirs, ":")

-- ── sesh ───────────────────────────────────────────────────────────────────
-- sesh drives Rex natively (multiplexer = "auto" picks Rex inside a Rex pane).
-- Adapted from the sesh README's "Picker popup and keybindings" section.

-- Run sesh in the background and return its output (for non-interactive
-- commands such as `sesh last`).
local function run_sesh(ctx, args)
  local r = rex.exec({ sesh, unpack(args) }, {
    env = {
      HOME = home,
      PATH = path,
      REX_BLOCK = ctx.block_id or "rex",
      SESH_REX_CLIENT = ctx.client_id or "",
    },
    timeout = 10,
  })
  if r == nil or not r.ok then
    error(r and r.stderr or ("sesh " .. args[1] .. " failed"), 0)
  end
  return r.stdout
end

-- Open sesh in a floating pane that closes when sesh exits.
-- bounds = { x, y, width, height } as fractions of the window.
local function popup(ctx, args, bounds)
  local ok, err = rex.session.new_layer({
    bounds = bounds,
    focus = true,
    layout = rex.layout.block({
      flavor = "com.superlogical.terminal.shell",
      options = {
        command = {
          "/usr/bin/env",
          "PATH=" .. path,
          "SESH_REX_CLIENT=" .. (ctx.client_id or ""),
          sesh,
          unpack(args),
        },
        shell = "none", -- start sesh directly, skipping login-shell startup
      },
    }),
  })
  if ok == nil then
    error(err, 0)
  end
end

rex.action({
  name = "sesh_pick",
  title = "Sesh Picker",
  category = "Sessions",
  run = function(ctx)
    -- Same flags as tmux's prefix+; picker: icons, no duplicates, hide the
    -- current session, separator-aware matching.
    popup(ctx, { "picker", "-idHs" }, { 0.1, 0.1, 0.8, 0.8 })
  end,
})

rex.action({
  name = "sesh_url",
  title = "Sesh Open URLs",
  category = "Sessions",
  run = function(ctx)
    if run_sesh(ctx, { "url", "--list" }):match("^%s*$") then
      error("No URLs in this pane", 0)
    end
    popup(ctx, { "url" }, { 0.25, 0.1, 0.5, 0.8 })
  end,
})

rex.action({
  name = "sesh_last",
  title = "Sesh Last Session",
  category = "Sessions",
  run = function(ctx)
    run_sesh(ctx, { "last" })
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
