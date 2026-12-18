-- On Omarchy (Arch), defer to whatever colorscheme `omarchy theme set` picked.
-- Omarchy regenerates this file per theme and it names a different plugin for
-- each one (tokyonight.nvim, gruvbox.nvim, nightfox.nvim, ...), so there is no
-- catppuccin to configure — hence the early return rather than a merge.
--
-- The file only exists where Omarchy does, so macOS falls through to the
-- hardcoded mocha config below. Same optional-include trick as ghostty's
-- `config-file = ?"..."`; no OS detection needed.
--
-- Transparency does NOT come along for the ride (Omarchy's generated specs
-- don't set it), so it is reapplied colorscheme-agnostically in
-- lua/config/autocmds.lua.
local omarchy_theme = vim.fn.expand("~/.local/state/omarchy/current/theme/neovim.lua")
if vim.uv.fs_stat(omarchy_theme) then
  return dofile(omarchy_theme)
end

return {
  {
    "catppuccin/nvim",

    lazy = true,
    name = "catppuccin",

    opts = {
      transparent_background = true,
      flavour = "mocha",
      float = {
        transparent = true,
        solid = false,
      },
      highlight_overrides = {
        --@param cp palette
        all = function(cp)
          return {
            ["@tag.attribute.tsx"] = { fg = cp.lavender, style = clear },
            ["@tag.delimiter.tsx"] = { fg = cp.mauve, style = clear },
            ["@tag.tsx"] = { fg = cp.mauve, style = clear },
          }
        end,
      },
      integrations = {
        aerial = true,
        alpha = true,
        cmp = true,
        dashboard = true,
        flash = true,
        gitsigns = true,
        headlines = true,
        illuminate = true,
        indent_blankline = { enabled = true },
        leap = true,
        lsp_trouble = true,
        mason = true,
        markdown = true,
        mini = true,
        native_lsp = {
          enabled = true,
          underlines = {
            errors = { "undercurl" },
            hints = { "undercurl" },
            warnings = { "undercurl" },
            information = { "undercurl" },
          },
        },
        navic = { enabled = true, custom_bg = "lualine" },
        neotest = true,
        neotree = true,
        noice = true,
        snacks = { enabled = true },
        semantic_tokens = true,
        telescope = true,
        treesitter = true,
        treesitter_context = true,
        which_key = true,
      },
    },
  },

  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "catppuccin-mocha",
    },
  },
}
