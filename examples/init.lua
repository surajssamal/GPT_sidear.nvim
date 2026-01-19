-- Example configuration for GPT Sidebar
-- Place relevant sections in your ~/.config/nvim/init.lua or lua config files

-- Example 1: Basic setup with lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  {
    dir = "~/Desktop/trying_lua/gpt-sidebar.nvim",
    config = function()
      require("gpt-sidebar").setup({
        -- Default configuration
        width = 50,
        position = "right",
        gpt_url = "https://huggingface.co/chat/",
        auto_open_browser = true,
        toggle_key = "<leader>gt",
        send_key = "<CR>",
        new_chat_key = "<leader>gn",
        close_key = "q",
      })
    end,
  },
})

-- Example 2: Custom keybindings
require("gpt-sidebar").setup({
  toggle_key = "<C-g>",     -- Ctrl+g to toggle
  send_key = "<leader>s",   -- <leader>s to send
  new_chat_key = "<C-n>",   -- Ctrl+n for new chat
  close_key = "<Esc>",      -- Escape to close
})

-- Example 3: Left sidebar with wider width
require("gpt-sidebar").setup({
  width = 70,
  position = "left",
})

-- Example 4: Without plugin manager (manual setup)
vim.opt.runtimepath:append(vim.fn.expand("~/Desktop/trying_lua/gpt-sidebar.nvim"))
require("gpt-sidebar").setup()

-- Example 5: Additional custom keybindings
vim.keymap.set("n", "<leader>go", ":GPTSidebarOpen<CR>", { desc = "Open GPT Sidebar" })
vim.keymap.set("n", "<leader>gc", ":GPTSidebarClose<CR>", { desc = "Close GPT Sidebar" })
vim.keymap.set("n", "<leader>gn", ":GPTSidebarNewChat<CR>", { desc = "New GPT Chat" })

-- Example 6: Integration with telescope (optional)
-- You can add a telescope extension to search through chat history
-- This is an idea for future enhancement

-- Example 7: Auto-commands for specific behaviors
vim.api.nvim_create_autocmd("VimEnter", {
  pattern = "*",
  callback = function()
    -- Automatically open sidebar on startup (optional)
    -- require("gpt-sidebar").open()
  end,
})

-- Example 8: Using with specific file types
vim.api.nvim_create_autocmd("FileType", {
  pattern = {"python", "lua", "javascript", "rust"},
  callback = function()
    -- Add file-type specific keybindings
    vim.keymap.set("n", "<leader>ga", function()
      -- Get the current function and ask GPT to explain it
      local line = vim.api.nvim_get_current_line()
      require("gpt-sidebar").open()
      -- TODO: Could auto-fill the message with context
    end, { buffer = true, desc = "Ask GPT about current code" })
  end,
})
