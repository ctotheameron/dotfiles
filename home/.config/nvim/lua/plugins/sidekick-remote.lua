-- Adds a travelling mode to sidekick: its tmux sessions come from pomme.
-- Separate from ai.lua so it layers on whatever sidekick setup is there.
-- See lua/util/sidekick_remote.lua for how it switches on.
return {
  {
    "folke/sidekick.nvim",
    -- opts functions run once the plugin is on the runtimepath and before its
    -- config, which is the moment sidekick's modules can be patched.
    opts = function()
      require("util.sidekick_remote").setup()
    end,
  },
}
