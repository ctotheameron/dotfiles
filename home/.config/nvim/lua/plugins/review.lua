return {
  {
    "smnatale/remark.nvim",
    opts = {
      open = "vsplit", -- where :RemarkView opens: "vsplit", "split", "tab", "current"
      snippets = true, -- include the commented code
      signs = true,
      sign_text = "▎",
      virtual_text = true, -- the first line of each remark at the end of its code
      github = {
        mode = "run", -- "run" creates the pending review w/o copy-pasting
        open = true, -- w/ "run", open the PR in the browser to submit the review
      },
    },
    keys = {
      -- these sit in LazyVim's <leader>g git group; letters avoid its own maps
      { "<leader>gr", "<cmd>RemarkStart<cr>", desc = "Review: new (asks first)" },
      -- one comment
      { "<leader>gc", "<cmd>RemarkComment<cr>", mode = { "n", "x" }, desc = "Review: comment on line/selection" },
      { "<leader>gC", "<cmd>RemarkComment!<cr>", desc = "Review: comment on file" },
      { "<leader>ge", "<cmd>RemarkEdit<cr>", desc = "Review: edit comment" },
      { "<leader>gx", "<cmd>RemarkDelete<cr>", desc = "Review: delete comment" },
      -- all comments (after gq, step through them with ]q / [q)
      { "<leader>gm", "<cmd>RemarkComments<cr>", desc = "Review: list comments" },
      { "<leader>gq", "<cmd>RemarkExport quickfix<cr>", desc = "Review: comments to quickfix" },
      { "<leader>gv", "<cmd>RemarkView<cr>", desc = "Review: view" },
      -- send the review out (gS replaces the Git Stash picker, unbound in snacks.lua)
      { "<leader>gy", "<cmd>RemarkDone<cr>", desc = "Review: yank to clipboard" },
      { "<leader>gS", "<cmd>RemarkExport github<cr>", desc = "Review: submit to GitHub" },
      { "<leader>gX", "<cmd>RemarkClear<cr>", desc = "Review: clear all comments (asks first)" },
    },
  },
}
