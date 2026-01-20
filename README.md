# GPT Sidebar for Neovim

A Neovim plugin that provides a sidebar interface for chatting with GPT using free web-based services. No API keys required!

## Features

- 🎯 **No API Keys Required** - Uses free web-based GPT services via browser automation
- 📱 **Beautiful Sidebar UI** - Clean, intuitive interface that integrates seamlessly with Neovim
- 🔄 **Real-time Streaming** - Get responses as they're generated
- 💬 **Chat History** - Keep track of your conversation
- ⌨️ **Keyboard-driven** - Fully operable with vim keybindings
- 🌐 **Multiple GPT Services** - Supports HuggingChat, and other free services

## Demo

```
╔══════════════════════════════════════════════╗
║          GPT Sidebar (Browser Mode)         ║
╚══════════════════════════════════════════════╝

── Chat History ──

You:
  How do I create a for loop in Lua?

GPT:
  In Lua, you can create a for loop in several ways:
  
  1. Numeric for loop:
     for i = 1, 10 do
       print(i)
     end
  
  2. Generic for loop:
     for key, value in pairs(table) do
       print(key, value)
     end

── Your Message ──

Type your message here...

Press <CR> to send | <leader>gn for new chat | q to close
```

## Installation

### Prerequisites

1. Neovim >= 0.7.0
2. Python 3.8+
3. Playwright (for browser automation)

### Install Plugin

Using [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "gpt-sidebar.nvim",
  dir = "{directory where the modules are saved}",
  config = function()
    require("gpt-sidebar").setup({
      -- Optional configuration
      width = 50,
      position = "right", -- "left" or "right"
      gpt_url = "https://huggingface.co/chat/",
      auto_open_browser = true,
    })
  end,
}
```

Using [packer.nvim](https://github.com/wbthomason/packer.nvim):

```lua
use {
"{directory where the modules are saved}"
  config = function()
    require("gpt-sidebar").setup()
  end,
}
```

### Install Dependencies

```bash
# Install Python dependencies
cd "{directory where the modules are saved}"
pip install -r requirements.txt

# Install Playwright browsers
playwright install chromium
```

## Usage

### Commands

- `:GPTSidebarToggle` - Toggle the sidebar
- `:GPTSidebarOpen` - Open the sidebar
- `:GPTSidebarClose` - Close the sidebar
- `:GPTSidebarSend` - Send the current message
- `:GPTSidebarNewChat` - Start a new chat session

### Default Keybindings

- `<leader>gt` - Toggle sidebar
- `<CR>` (in sidebar) - Send message
- `<leader>gn` (in sidebar) - New chat
- `q` (in sidebar) - Close sidebar

### Workflow

1. Open the sidebar with `:GPTSidebarToggle` or `<leader>gt`
2. A browser window will automatically open (in the background)
3. Type your message in the "Your Message" section
4. Press `<CR>` to send
5. Wait for the response to appear in the chat history

## Configuration

```lua
require("gpt-sidebar").setup({
  -- Sidebar width in columns
  width = 50,
  
  -- Position: "left" or "right"
  position = "right",
  
  -- GPT service URL (free options below)
  gpt_url = "https://huggingface.co/chat/",
  
  -- Auto-open browser on first use
  auto_open_browser = true,
  
  -- Keybindings
  toggle_key = "<leader>gt",
  send_key = "<CR>",
  new_chat_key = "<leader>gn",
  close_key = "q",
})
```

## Supported Free GPT Services

### HuggingChat (Default)
```lua
gpt_url = "https://huggingface.co/chat/"
```
- No account required
- Multiple model options
- Good response quality

### Other Options

You can try other free GPT services by changing the `gpt_url`. The plugin will attempt to auto-detect input fields and response areas.

## How It Works

1. **Neovim Plugin** (Lua) - Provides the sidebar UI and commands
2. **Python Bridge** - Uses Playwright to automate a real browser
3. **Browser** - Interacts with free GPT web services
4. **Communication** - JSON-RPC between Neovim and Python bridge

The plugin spawns a Python process that controls a Chromium browser instance. When you send a message, it:
1. Types your message into the web interface
2. Clicks the send button
3. Waits for and extracts the response
4. Sends it back to Neovim to display

## Troubleshooting

### Browser doesn't open
- Check that Playwright is installed: `python3 -c "import playwright"`
- Install Chromium: `playwright install chromium`

### Can't find input field
- The web interface may have changed
- Check `/tmp/gpt-sidebar-debug.png` for a screenshot
- Try a different `gpt_url`

### Response not extracted
- Look at the browser window - the response may be there
- The plugin may need updates for the specific site's HTML structure

### Bridge process crashes
- Check Python errors: `:messages` in Neovim
- Run the bridge manually: `python3 python/bridge.py`

## Development

### Project Structure

```
gpt-sidebar.nvim/
├── lua/
│   └── gpt-sidebar/
│       ├── init.lua      # Main plugin logic
│       ├── ui.lua        # Sidebar UI
│       └── bridge.lua    # Communication with Python
├── plugin/
│   └── gpt-sidebar.lua   # Plugin entry point
├── python/
│   └── bridge.py         # Browser automation
├── requirements.txt
└── README.md
```

### Contributing

Contributions are welcome! Areas for improvement:
- Support for more GPT services
- Better response extraction
- Streaming responses
- Code syntax highlighting in responses
- Context from current buffer

## License

MIT License - See LICENSE file for details

## Acknowledgments

- Uses [Playwright](https://playwright.dev/) for browser automation
- Inspired by the need for free GPT access in Neovim

## FAQ

**Q: Do I need an API key?**
A: No! That's the whole point. This plugin uses free web-based GPT services.

**Q: Is this against the terms of service?**
A: This plugin just automates what you would do manually in a browser. Check each service's ToS to be sure.

**Q: Can I use this with ChatGPT?**
A: OpenAI requires authentication. This works best with services that don't require login like HuggingChat.

**Q: Why is it slow?**
A: It's automating a real browser, which is slower than API calls. But it's free!

**Q: Can I hide the browser window?**
A: Currently it runs in non-headless mode so you can see what's happening. Headless mode may be added in the future.
