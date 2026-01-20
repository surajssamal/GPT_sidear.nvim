# Quick Start Guide

Get up and running with GPT Sidebar in 5 minutes!

## Step 1: Install Dependencies

```bash
cd ~/Desktop/trying_lua/gpt-sidebar.nvim
chmod +x install.sh
./install.sh
```

This will install:
- Playwright (Python browser automation library)
- Chromium browser

## Step 2: Add to Neovim Config

### For lazy.nvim users

Add to your `~/.config/nvim/lua/plugins/gpt-sidebar.lua`:

```lua
return {
  {
    dir = "{directory where the modules are saved}",
    config = function()
      require("gpt-sidebar").setup()
    end,
  }
}
```

Or add to your main config file:

```lua
require("lazy").setup({
  -- ... other plugins ...
  {
    dir = "{directory where the modules are saved}".
    config = function()
      require("gpt-sidebar").setup()
    end,
  },
})
```

### For init.lua users (without plugin manager)

Add to `~/.config/nvim/init.lua`:

```lua
-- Add the plugin to runtime path
vim.opt.runtimepath:append("{directory where the modules are saved}")

-- Setup the plugin
require("gpt-sidebar").setup()
```

## Step 3: Restart Neovim

Close and reopen Neovim, or run:

```vim
:source $MYVIMRC
```

## Step 4: Try It Out!

1. Open Neovim
2. Press `<leader>gt` (default: `\gt`) or run `:GPTSidebarToggle`
3. A browser window will open automatically
4. Type your question in the sidebar
5. Press `<Enter>` to send
6. Wait for the response!

## Example Usage

```
You: How do I read a file in Lua?

GPT: To read a file in Lua, you can use the io.open() function...
```

## Keyboard Shortcuts

| Key | Action |
|-----|--------|
| `<leader>gt` | Toggle sidebar on/off |
| `<CR>` (Enter) | Send message |
| `<leader>gn` | Start new chat |
| `q` | Close sidebar |

## Customize

Want to change settings? Update your setup:

```lua
require("gpt-sidebar").setup({
  width = 60,              -- Wider sidebar
  position = "left",       -- Move to left side
  toggle_key = "<C-g>",    -- Use Ctrl-g to toggle
})
```

## Troubleshooting

### "Bridge script not found"
Make sure you're using the full path in your config:
```lua
dir = vim.fn.expand("{directory where the modules are saved}")
```

### "Playwright not installed"
Run the installation script again:
```bash
./install.sh
```

### No response from GPT
1. Check if the browser window opened
2. Look for any prompts or CAPTCHAs in the browser
3. The web service might be down - try again in a moment

## Need Help?

- Check the full README.md for detailed documentation
- Report issues on the GitHub repository
- The browser window shows what's happening - watch it for clues!

## What's Next?

- Try asking coding questions
- Use it for debugging help
- Get explanations of complex concepts
- Generate code snippets

Have fun! 🎉
