-- Ctrl-hjkl navigation across nvim splits and multiplexer panes (tmux or
-- Rex). One mapping table drives both.
--
-- The multiplexer passes Ctrl-hjkl through to nvim when the pane runs vim
-- (tmux: vim-tmux-navigator in tmux.conf; Rex: rex-navigator's companion in
-- rex/init.lua). nvim always moves first. Only at a split edge does the key
-- leave nvim and go to the multiplexer. tmux wins when both are present
-- (tmux running inside a Rex pane).
local function in_tmux()
  return vim.env.TMUX ~= nil and vim.env.TMUX ~= ""
end

local function in_rex()
  return vim.env.REX_BLOCK ~= nil and vim.env.REX_BLOCK ~= ""
end

local function navigate(wincmd, direction)
  local previous = vim.api.nvim_get_current_win()
  vim.cmd("wincmd " .. wincmd)
  if vim.api.nvim_get_current_win() ~= previous then
    return
  end

  if in_tmux() then
    local command = {
      left = "TmuxNavigateLeft",
      down = "TmuxNavigateDown",
      up = "TmuxNavigateUp",
      right = "TmuxNavigateRight",
    }
    pcall(vim.cmd, command[direction])
  elseif in_rex() then
    -- Hands focus to the neighbouring Rex pane via the rex CLI.
    pcall(function()
      require("rex-navigator").navigate(wincmd)
    end)
  end
end

local function go(wincmd, direction)
  return function()
    navigate(wincmd, direction)
  end
end

return {
  {
    "christoomey/vim-tmux-navigator",
    cmd = {
      "TmuxNavigateLeft",
      "TmuxNavigateDown",
      "TmuxNavigateUp",
      "TmuxNavigateRight",
      "TmuxNavigatePrevious",
    },
    init = function()
      -- This file owns the mappings, so the plugin must not add its own.
      vim.g.tmux_navigator_no_mappings = 1
    end,
    keys = {
      { "<C-h>", go("h", "left"), desc = "Navigate left (nvim/mux)" },
      { "<C-j>", go("j", "down"), desc = "Navigate down (nvim/mux)" },
      { "<C-k>", go("k", "up"), desc = "Navigate up (nvim/mux)" },
      -- mode "t" so the rightward handoff also works from terminal buffers,
      -- which otherwise swallow the key. Only <C-l> needs this: terminals sit
      -- at the right edge in this layout, and the other directions land on
      -- regular nvim windows.
      { "<C-l>", go("l", "right"), mode = { "n", "t" }, desc = "Navigate right (nvim/mux)" },
      { "<C-\\>", "<cmd>TmuxNavigatePrevious<cr>", desc = "Navigate to previous pane" },
    },
  },

  -- Rex counterpart of vim-tmux-navigator. Its own mappings are off: the keys
  -- above call it at a split edge when running inside Rex. Its Rex-side
  -- companion is loaded from this checkout by rex/init.lua, so it must stay
  -- installed (lazy = false) even outside Rex.
  {
    "baggiponte/rex-navigator.nvim",
    main = "rex-navigator",
    lazy = false,
    opts = {
      mappings = false,
      terminal = false,
    },
  },
}
