-- Claude Code inside Neovim (https://github.com/coder/claudecode.nvim).
--
-- Everything lives under <leader>a ("AI"), next to Codex's <leader>ac:
--
--   <leader>aa   toggle Claude            (double "a": the quickest one)
--   <C-,>        toggle Claude from anywhere, also inside the Claude terminal
--   <leader>af   focus Claude
--   <leader>ar   resume a past session    <leader>aR   continue the last one
--   <leader>am   pick the model
--   <leader>ab   add this buffer to the context
--   <leader>as   send the selection (visual) / add the file under the cursor (file tree)
--   <leader>ay   accept Claude's diff     ("yes")
--   <leader>an   reject Claude's diff     ("no")
--   <leader>aX   close all open diffs
--
-- In the Claude terminal: <C-q> hides it (as in Codex), <C-h> jumps to the
-- window on the left, <C-\><C-n> leaves terminal mode.
return {
  {
    "coder/claudecode.nvim",
    dependencies = { "folke/snacks.nvim" },
    cmd = {
      "ClaudeCode",
      "ClaudeCodeFocus",
      "ClaudeCodeSelectModel",
      "ClaudeCodeAdd",
      "ClaudeCodeSend",
      "ClaudeCodeTreeAdd",
      "ClaudeCodeStatus",
      "ClaudeCodeStart",
      "ClaudeCodeStop",
      "ClaudeCodeOpen",
      "ClaudeCodeClose",
      "ClaudeCodeDiffAccept",
      "ClaudeCodeDiffDeny",
      "ClaudeCodeCloseAllDiffs",
    },
    opts = {
      terminal = {
        split_side = "right",
        split_width_percentage = 0.40,
      },
    },
    keys = {
      { "<leader>a", nil, desc = "AI (Claude / Codex)" },
      { "<leader>aa", "<cmd>ClaudeCode<cr>", desc = "Toggle Claude" },
      { "<C-,>", "<cmd>ClaudeCode<cr>", mode = { "n", "x", "i", "t" }, desc = "Toggle Claude" },
      { "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude" },
      { "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Resume Claude session" },
      { "<leader>aR", "<cmd>ClaudeCode --continue<cr>", desc = "Continue last Claude session" },
      { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select Claude model" },
      { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add buffer to Claude" },
      { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "x", desc = "Send selection to Claude" },
      {
        "<leader>as",
        "<cmd>ClaudeCodeTreeAdd<cr>",
        desc = "Add file to Claude",
        ft = { "NvimTree", "neo-tree", "oil", "minifiles", "netrw", "snacks_picker_list" },
      },
      { "<leader>ay", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept Claude diff" },
      { "<leader>an", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Reject Claude diff" },
      { "<leader>aX", "<cmd>ClaudeCodeCloseAllDiffs<cr>", desc = "Close all Claude diffs" },
    },
    init = function()
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "claudecode",
        group = vim.api.nvim_create_augroup("ClaudeCodeTerminalKeys", { clear = true }),
        callback = function(args)
          local map = function(lhs, rhs, desc)
            vim.keymap.set("t", lhs, rhs, { buffer = args.buf, silent = true, desc = desc })
          end
          map("<C-q>", "<cmd>ClaudeCode<cr>", "Hide Claude")
          map("<C-h>", "<C-\\><C-n><C-w>h", "Go to the window on the left")
        end,
      })
    end,
  },
}
