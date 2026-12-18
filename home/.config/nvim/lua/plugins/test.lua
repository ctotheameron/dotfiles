return {
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-neotest/neotest-jest",
      "marilari88/neotest-vitest",
      "nvim-treesitter/nvim-treesitter",
      "ashton/neotest-gleam-unitest",
    },
    opts = {
      adapters = {
        "neotest-jest",
        ["neotest-vitest"] = {},
        "neotest-gleam-unitest",
      },
    },
  },
}
