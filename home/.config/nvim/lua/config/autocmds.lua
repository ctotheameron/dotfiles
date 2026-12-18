-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")
--
-- markdown`...` tagged templates: dedent + highlight as markdown
require("config.md-template-hl").setup()

vim.api.nvim_create_autocmd("BufEnter", {
  group = vim.api.nvim_create_augroup("SnacksPickerNetrwReplacement", { clear = true }),
  desc = "Open Snacks files picker when opening a directory",
  callback = function(args)
    local bufname = vim.api.nvim_buf_get_name(args.buf)
    if vim.fn.isdirectory(bufname) == 1 then
      -- Wipe the empty directory buffer so it doesn't linger
      vim.api.nvim_buf_delete(args.buf, { force = true })
      -- Open standard Snacks file picker targeted to that directory
      Snacks.picker.files({ cwd = bufname })
    end
  end,
})

-- Keep the editor background transparent so ghostty's background-opacity shows
-- through. Catppuccin has its own `transparent_background` option, but on
-- Omarchy the colorscheme is whatever `omarchy theme set` chose (see
-- lua/plugins/colorscheme.lua) and those plugins each spell transparency
-- differently — or not at all. Clearing the backgrounds after any colorscheme
-- loads is plugin-agnostic, so it survives a theme switch.
--
-- Only groups that paint large areas of chrome are cleared. Groups whose whole
-- job is to stand out against the buffer — CursorLine, Visual, PmenuSel,
-- selection and diff highlights — deliberately keep their backgrounds, since
-- making those transparent removes the thing they exist to show.
local TRANSPARENT_GROUPS = {
  -- editor body
  "Normal",
  "NormalNC",
  "NormalSB", -- LazyVim sidebar variant
  "EndOfBuffer",
  -- gutter
  "SignColumn",
  "FoldColumn",
  "LineNr",
  "CursorLineNr",
  -- floats
  "NormalFloat",
  "FloatBorder",
  "FloatTitle",
  "FloatFooter",
  "Pmenu",
  -- statusline / tabline / winbar
  "StatusLine",
  "StatusLineNC",
  "StatusLineTerm",
  "StatusLineTermNC",
  "TabLine",
  "TabLineFill",
  "TabLineSel",
  "WinBar",
  "WinBarNC",
  -- separators and messages
  "WinSeparator",
  "VertSplit",
  "MsgArea",
  "MsgSeparator",
}

local function clear_backgrounds()
  for _, group in ipairs(TRANSPARENT_GROUPS) do
    -- Read/modify/write rather than nvim_set_hl(0, g, { bg = "none" }):
    -- set_hl replaces the whole definition, which would drop fg, bold, and
    -- the rest along with the background.
    local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
    if ok and not vim.tbl_isempty(hl) and (hl.bg or hl.ctermbg) then
      hl.bg, hl.ctermbg = nil, nil
      vim.api.nvim_set_hl(0, group, hl)
    end
  end
end

-- Runs on several events because the chrome groups (StatusLine, WinBar,
-- TabLine) get repainted *after* ColorScheme fires: autocmds for one event run
-- in registration order, and plugins loading on VeryLazy set their own
-- highlights later still. Clearing only on ColorScheme leaves those opaque
-- while Normal correctly goes transparent — the exact half-working state this
-- replaces. The repaint is one-time rather than periodic, so once the clear
-- lands last it sticks.
local transparent_group =
  vim.api.nvim_create_augroup("TransparentBackground", { clear = true })

vim.api.nvim_create_autocmd({ "ColorScheme", "UIEnter" }, {
  group = transparent_group,
  desc = "Clear background highlights so the terminal shows through",
  callback = function()
    vim.schedule(clear_backgrounds)
  end,
})

-- LazyVim fires this once plugins that defer themselves have loaded.
vim.api.nvim_create_autocmd("User", {
  pattern = "VeryLazy",
  group = transparent_group,
  desc = "Re-clear backgrounds after deferred plugins set their highlights",
  callback = function()
    vim.schedule(clear_backgrounds)
  end,
})

-- Run once at load, not only from the autocmds above. LazyVim defers
-- config.autocmds to VeryLazy when nvim starts with no file arguments (the
-- dashboard path), by which point ColorScheme, UIEnter and VeryLazy have all
-- already fired — so the handlers registered above would not run until the next
-- theme change, and the editor would come up opaque. Starting with a file
-- argument loads this file early instead, where the autocmds do the work.
vim.schedule(clear_backgrounds)
