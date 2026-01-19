# Testing Guide

How to test and verify the GPT Sidebar plugin works correctly.

## Pre-Installation Testing

### 1. Verify Prerequisites

```bash
# Check Python version (need 3.8+)
python3 --version

# Check pip
pip3 --version

# Check Neovim version (need 0.7.0+)
nvim --version
```

## Installation Testing

### 2. Run Installation Script

```bash
cd ~/Desktop/trying_lua/gpt-sidebar.nvim
./install.sh
```

Expected output:
```
✓ Python 3 found: Python 3.x.x
✓ pip3 found
📦 Installing Python dependencies...
🌐 Installing Playwright browsers...
✅ Installation complete!
```

### 3. Verify Playwright Installation

```bash
# Test Playwright
python3 -c "from playwright.async_api import async_playwright; print('✓ Playwright OK')"

# Check if Chromium is installed
python3 -c "import asyncio; from playwright.async_api import async_playwright; asyncio.run(async_playwright().start())"
```

Should print: `✓ Playwright OK`

## Configuration Testing

### 4. Add to Neovim Config

Create a test config file: `~/.config/nvim/test-gpt-sidebar.lua`

```lua
-- Test configuration
vim.opt.runtimepath:append(vim.fn.expand("~/Desktop/trying_lua/gpt-sidebar.nvim"))

require("gpt-sidebar").setup({
  width = 50,
  position = "right",
})

-- Add a test command
vim.api.nvim_create_user_command("TestGPT", function()
  print("GPT Sidebar plugin loaded!")
  require("gpt-sidebar").toggle()
end, {})
```

Load the test config:
```bash
nvim -u ~/.config/nvim/test-gpt-sidebar.lua
```

### 5. Test Commands

In Neovim, run:
```vim
:TestGPT
```

You should see:
- Message: "GPT Sidebar plugin loaded!"
- Sidebar window appears on the right
- Python process starts (check with `:messages`)

## Functional Testing

### 6. Test Sidebar UI

Check that the sidebar displays:
```
╔══════════════════════════════════════════════╗
║          GPT Sidebar (Browser Mode)         ║
╚══════════════════════════════════════════════╝

── Your Message ──

Type your message here...
```

### 7. Test Browser Initialization

Wait a few seconds after opening the sidebar.

Expected:
- Browser window appears
- Browser navigates to HuggingChat
- No error messages in `:messages`

Check for errors:
```vim
:messages
```

### 8. Test Message Sending

1. In the sidebar, type: "Hello, can you hear me?"
2. Press `<Enter>`
3. Wait for response

Expected:
- Your message appears in chat history
- "⏳ Thinking..." indicator shows
- Response appears after 5-15 seconds
- Response replaces thinking indicator

### 9. Test All Commands

| Command | Expected Result |
|---------|----------------|
| `:GPTSidebarToggle` | Opens/closes sidebar |
| `:GPTSidebarOpen` | Opens sidebar (if closed) |
| `:GPTSidebarClose` | Closes sidebar (if open) |
| `:GPTSidebarNewChat` | Clears chat history |

### 10. Test Keybindings

| Key | Expected Result |
|-----|----------------|
| `<leader>gt` | Toggle sidebar |
| `<CR>` (in sidebar) | Send message |
| `<leader>gn` (in sidebar) | New chat |
| `q` (in sidebar) | Close sidebar |

## Error Testing

### 11. Test Error Handling

#### Test: Browser closed manually
1. Open sidebar
2. Manually close the browser window
3. Try to send a message
4. Expected: Error message about browser not responding

#### Test: No internet connection
1. Disconnect internet
2. Try to open sidebar
3. Expected: Timeout error or connection error

#### Test: Invalid message
1. Leave message blank
2. Press Enter
3. Expected: Warning message "Please enter a message"

## Performance Testing

### 12. Test Response Times

Send these test messages and measure time:

1. "Hello" - Simple greeting (fast)
2. "Explain quantum computing" - Complex topic (slower)
3. "Write a Python function to sort a list" - Code generation

Typical response times:
- Simple: 3-5 seconds
- Complex: 8-15 seconds
- Code: 5-10 seconds

### 13. Test Multiple Messages

Send 5 messages in a row:
1. Each should appear in history
2. Responses should not overlap
3. No memory issues

## Integration Testing

### 14. Test with Different Neovim Configs

Try with:
- Plain Neovim (no other plugins)
- With other UI plugins (telescope, neo-tree, etc.)
- With different colorschemes

### 15. Test Window Management

1. Open sidebar
2. Split window (`:split`, `:vsplit`)
3. Switch between windows
4. Close other windows
5. Sidebar should remain stable

## Manual Browser Testing

### 16. Test GPT Service Directly

1. Open sidebar (browser opens automatically)
2. In the browser, manually type a message
3. Verify the site works normally
4. Check that the plugin can still send messages

## Debug Testing

### 17. Check Debug Screenshot

If response extraction fails:
```bash
ls -la /tmp/gpt-sidebar-debug.png
```

Should exist after a failed message.
Open it to see what the browser saw.

### 18. Check Python Process

```bash
# Find the Python bridge process
ps aux | grep bridge.py

# Should show:
# python3 /home/nox/Desktop/trying_lua/gpt-sidebar.nvim/python/bridge.py
```

### 19. Test Bridge Manually

You can test the Python bridge directly:

```bash
cd ~/Desktop/trying_lua/gpt-sidebar.nvim/python
python3 bridge.py
```

Then type (followed by Enter):
```json
{"id": 1, "command": "init_browser", "params": {"url": "https://huggingface.co/chat/"}}
```

Expected: Browser opens, JSON response printed

## Cleanup Testing

### 20. Test Plugin Cleanup

1. Open sidebar
2. Quit Neovim (`:qa`)
3. Check that Python process stops:
```bash
ps aux | grep bridge.py
# Should return nothing
```

4. Check that browser closes
   - Browser window should close automatically

## Regression Testing Checklist

After making changes, verify:

- [ ] Plugin loads without errors
- [ ] Sidebar UI renders correctly
- [ ] Browser opens automatically
- [ ] Can send messages
- [ ] Responses appear
- [ ] All keybindings work
- [ ] Commands work
- [ ] New chat works
- [ ] Close/reopen works
- [ ] No memory leaks (test with multiple open/close cycles)
- [ ] Python process cleans up on exit

## Reporting Issues

If you find bugs, collect:

1. Neovim version: `:version`
2. Python version: `python3 --version`
3. Playwright version: `pip3 show playwright`
4. Error messages: `:messages`
5. Python errors: Check stderr output
6. Debug screenshot: `/tmp/gpt-sidebar-debug.png`
7. Steps to reproduce

## Success Criteria

Plugin is working correctly if:

✅ Sidebar opens without errors  
✅ Browser opens automatically  
✅ Can type messages  
✅ Responses appear in chat history  
✅ All keybindings work  
✅ Can start new chat  
✅ Plugin cleans up on exit  
✅ No memory leaks or crashes  

## Performance Benchmarks

Target performance:
- Plugin load time: < 100ms
- Sidebar open time: < 500ms
- Browser init time: < 5 seconds
- Simple message response: < 10 seconds
- UI rerender time: < 50ms
- Memory usage: < 100MB (Python + browser)

## Automated Testing (Future)

Potential automated tests:
- Unit tests for Lua modules
- Integration tests for bridge communication
- Browser automation tests
- UI rendering tests
- Performance regression tests

---

Happy Testing! 🧪
