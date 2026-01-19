# Project Structure

Complete overview of the GPT Sidebar plugin architecture.

## Directory Layout

```
gpt-sidebar.nvim/
├── plugin/                 # Plugin entry point
│   └── gpt-sidebar.lua    # Main plugin loader
│
├── lua/gpt-sidebar/       # Core Lua modules
│   ├── init.lua           # Main module with setup() and public API
│   ├── ui.lua             # Sidebar UI and rendering
│   └── bridge.lua         # Communication with Python bridge
│
├── python/                # Browser automation
│   └── bridge.py          # Python script using Playwright
│
├── examples/              # Configuration examples
│   └── init.lua           # Sample configurations
│
├── docs/                  # Documentation
│   ├── README.md          # Main documentation
│   ├── QUICKSTART.md      # Quick start guide
│   ├── CHANGELOG.md       # Version history
│   └── PROJECT_STRUCTURE.md (this file)
│
├── requirements.txt       # Python dependencies
├── install.sh            # Automated installation script
├── LICENSE               # MIT License
└── .gitignore           # Git ignore rules
```

## Module Architecture

### 1. Entry Point (`plugin/gpt-sidebar.lua`)
- Loaded automatically by Neovim
- Checks if plugin already loaded
- Calls initial setup

### 2. Core Module (`lua/gpt-sidebar/init.lua`)
- Exports main API: `setup()`, `toggle()`, `open()`, `close()`
- Manages plugin configuration
- Registers user commands
- Sets up keybindings
- Holds plugin state (buffers, windows, jobs)

### 3. UI Module (`lua/gpt-sidebar/ui.lua`)
- Creates and manages the sidebar window
- Renders chat interface
- Handles user input
- Displays chat history
- Manages buffer content and keybindings

### 4. Bridge Module (`lua/gpt-sidebar/bridge.lua`)
- Spawns and manages Python process
- JSON-RPC communication with Python
- Command/response handling
- Async callbacks for responses

### 5. Python Bridge (`python/bridge.py`)
- Uses Playwright for browser automation
- Manages browser instance lifecycle
- Finds input fields and response areas
- Extracts GPT responses
- Returns data to Neovim via JSON

## Communication Flow

```
┌─────────────┐         JSON-RPC          ┌──────────────┐
│   Neovim    │◄──────────────────────────►│    Python    │
│             │   (stdin/stdout pipes)     │    Bridge    │
│  Lua Plugin │                            │              │
└─────────────┘                            └──────┬───────┘
      │                                           │
      │ User Input                                │ Playwright
      │ (sidebar)                                 │ Automation
      │                                           ▼
      │                                    ┌──────────────┐
      └────────────────────────────────────┤   Browser    │
                 Display Response          │  (Chromium)  │
                                          │              │
                                          └──────┬───────┘
                                                 │ HTTP
                                                 ▼
                                          ┌──────────────┐
                                          │  HuggingChat │
                                          │   (or other) │
                                          │   GPT Service│
                                          └──────────────┘
```

## Data Flow

### Sending a Message

1. User types message in sidebar
2. User presses `<CR>` (Enter)
3. UI module extracts message text
4. UI adds "Thinking..." to chat history
5. Bridge module sends JSON command to Python:
   ```json
   {
     "id": 1,
     "command": "send_message",
     "params": {"message": "How do I..."}
   }
   ```
6. Python bridge:
   - Finds input field in browser
   - Types the message
   - Clicks send button
   - Waits for response
   - Extracts response text
7. Python sends JSON response back:
   ```json
   {
     "id": 1,
     "result": {"response": "To do that, you..."}
   }
   ```
8. Bridge module receives response
9. Calls callback with response text
10. UI removes "Thinking..." and adds real response
11. UI re-renders sidebar

### Opening Sidebar

1. User runs `:GPTSidebarToggle` or presses `<leader>gt`
2. Init module calls UI's `create_sidebar()`
3. UI creates buffer and window
4. UI renders initial interface
5. Bridge starts Python process (if not running)
6. Bridge sends `init_browser` command
7. Python launches Chromium and navigates to GPT service
8. Browser window appears (visible to user)

## Configuration System

Default config in `init.lua`:
```lua
M.config = {
  width = 50,
  position = "right",
  gpt_url = "https://huggingface.co/chat/",
  auto_open_browser = true,
  toggle_key = "<leader>gt",
  send_key = "<CR>",
  new_chat_key = "<leader>gn",
  close_key = "q",
}
```

User overrides via `setup()`:
```lua
require("gpt-sidebar").setup({
  width = 70,  -- Override width
  -- Other options use defaults
})
```

## Key Components

### State Management
- `M.state` in init.lua holds runtime state
- Buffer and window IDs
- Python process handle
- Open/closed state

### Callback System
- Message ID tracking
- Async callback registry
- Automatic cleanup after response

### UI Rendering
- Full buffer rewrite on updates
- Cursor repositioning
- Section markers for parsing

### Browser Automation
- Adaptive selector matching
- Multiple fallback selectors
- Screenshot on error for debugging
- Timeout handling

## Extension Points

The plugin is designed to be extensible:

1. **Add new GPT services**: Change `gpt_url` config
2. **Custom UI themes**: Modify `render_ui()` in ui.lua
3. **Different browsers**: Change Playwright browser type
4. **Streaming responses**: Add polling loop in Python
5. **Context injection**: Modify message before sending
6. **Response processing**: Add Markdown rendering

## Dependencies

### Runtime
- Neovim >= 0.7.0 (for floating windows and Lua APIs)
- Python >= 3.8
- Playwright >= 1.40.0
- Chromium browser (installed via Playwright)

### Development
- Knowledge of Lua for plugin modifications
- Knowledge of Python for bridge modifications
- Understanding of JSON-RPC for protocol changes

## Testing

Manual testing workflow:
1. Open Neovim
2. Run `:GPTSidebarToggle`
3. Verify browser opens
4. Type a test message
5. Verify response appears
6. Test all keybindings
7. Test new chat functionality
8. Check error handling (disconnect browser, etc.)

## Future Enhancements

Potential improvements:
- [ ] Streaming response updates
- [ ] Multiple concurrent chats
- [ ] Chat history persistence
- [ ] Export chat to file
- [ ] Code block syntax highlighting
- [ ] Context from current buffer
- [ ] Selection-to-GPT keybinding
- [ ] Telescope integration for chat search
- [ ] Custom prompt templates
- [ ] Headless browser option
- [ ] Retry logic for failures
- [ ] Service health checking

## Troubleshooting

Common issues and their locations:

| Issue | Where to Look |
|-------|---------------|
| Plugin not loading | `plugin/gpt-sidebar.lua`, nvim config |
| UI not appearing | `lua/gpt-sidebar/ui.lua` |
| Browser not opening | `python/bridge.py`, Playwright install |
| No response | Python stderr, `/tmp/gpt-sidebar-debug.png` |
| Python errors | Bridge module, `:messages` in nvim |
| Keybindings not working | `lua/gpt-sidebar/init.lua`, `ui.lua` |

## Performance Considerations

- Browser automation is slower than API calls (3-10 seconds per response)
- Python process runs continuously (minimal memory overhead)
- UI redraws are efficient (small buffer size)
- No persistent storage (all in-memory)

## Security Notes

- No API keys stored
- No user data transmitted except to GPT service
- Browser runs in user's session (standard security)
- Network requests only to configured GPT service
- No telemetry or analytics

---

**Version**: 0.1.0  
**Date**: January 18, 2026  
**Author**: GPT Sidebar Contributors
