-- GPT Sidebar UI Module
local M = {}
local api = vim.api
local core = require("gpt-sidebar")

-- UI state
local chat_history = {}
local input_lines = {}

function M.create_sidebar()
  -- Create buffer
  local buf = api.nvim_create_buf(false, true)
  core.state.sidebar_buf = buf
  
  -- Set buffer options
  api.nvim_buf_set_option(buf, "buftype", "nofile")
  api.nvim_buf_set_option(buf, "swapfile", false)
  api.nvim_buf_set_option(buf, "filetype", "gpt-sidebar")
  api.nvim_buf_set_option(buf, "bufhidden", "hide")
  
  -- Calculate window dimensions
  local width = core.config.width
  local height = api.nvim_get_option("lines")
  
  -- Create window
  local win_opts = {
    relative = "editor",
    width = width,
    height = height - 2,
    col = core.config.position == "right" and (vim.o.columns - width) or 0,
    row = 0,
    style = "minimal",
    border = "rounded",
  }
  
  local win = api.nvim_open_win(buf, true, win_opts)
  core.state.sidebar_win = win
  
  -- Set window options
  api.nvim_win_set_option(win, "wrap", true)
  api.nvim_win_set_option(win, "linebreak", true)
  api.nvim_win_set_option(win, "cursorline", true)
  
  -- Set up buffer content
  M.render_ui()
  
  -- Set up keybindings
  M.setup_keybindings(buf)
  
  -- Set buffer as modifiable for input
  api.nvim_buf_set_option(buf, "modifiable", true)
end

function M.close_sidebar()
  if core.state.sidebar_win and api.nvim_win_is_valid(core.state.sidebar_win) then
    api.nvim_win_close(core.state.sidebar_win, true)
  end
  core.state.sidebar_win = nil
end

function M.render_ui()
  local buf = core.state.sidebar_buf
  if not buf or not api.nvim_buf_is_valid(buf) then
    return
  end
  
  api.nvim_buf_set_option(buf, "modifiable", true)
  
  local lines = {
    "╔══════════════════════════════════════════════╗",
    "║          GPT Sidebar (Browser Mode)         ║",
    "╚══════════════════════════════════════════════╝",
    "",
  }
  
  -- Add chat history
  if #chat_history > 0 then
    table.insert(lines, "── Chat History ──")
    table.insert(lines, "")
    for _, msg in ipairs(chat_history) do
      -- Add user messages
      if msg.role == "user" then
        table.insert(lines, "You:")
        for _, line in ipairs(vim.split(msg.content, "\n")) do
          table.insert(lines, "  " .. line)
        end
        table.insert(lines, "")
      else
        -- Add assistant messages
        table.insert(lines, "GPT:")
        for _, line in ipairs(vim.split(msg.content, "\n")) do
          table.insert(lines, "  " .. line)
        end
        table.insert(lines, "")
      end
    end
    table.insert(lines, "")
  end
  
  -- Add input section
  local input_start = #lines + 1
  table.insert(lines, "── Your Message ──")
  table.insert(lines, "")
  
  -- Add current input lines
  if #input_lines > 0 then
    for _, line in ipairs(input_lines) do
      table.insert(lines, line)
    end
  else
    table.insert(lines, "Type your message here...")
  end
  
  table.insert(lines, "")
  table.insert(lines, "")
  table.insert(lines, "Press <CR> to send | " .. core.config.new_chat_key .. " for new chat | " .. core.config.close_key .. " to close")
  
  api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  
  -- Move cursor to input area
  if core.state.sidebar_win and api.nvim_win_is_valid(core.state.sidebar_win) then
    api.nvim_win_set_cursor(core.state.sidebar_win, {input_start + 2, 0})
  end
end

function M.setup_keybindings(buf)
  local opts = { noremap = true, silent = true, buffer = buf }
  
  -- Send message
  vim.keymap.set("n", core.config.send_key, function()
    M.send_current_message()
  end, vim.tbl_extend("force", opts, { desc = "Send message" }))
  
  -- New chat
  vim.keymap.set("n", core.config.new_chat_key, function()
    require("gpt-sidebar").new_chat()
  end, vim.tbl_extend("force", opts, { desc = "New chat" }))
  
  -- Close
  vim.keymap.set("n", core.config.close_key, function()
    require("gpt-sidebar").close()
  end, vim.tbl_extend("force", opts, { desc = "Close sidebar" }))
end

function M.send_current_message()
  local buf = core.state.sidebar_buf
  if not buf or not api.nvim_buf_is_valid(buf) then
    return
  end
  
  -- Get all buffer lines
  local all_lines = api.nvim_buf_get_lines(buf, 0, -1, false)
  
  -- Find the input section
  local input_start = nil
  for i, line in ipairs(all_lines) do
    if line:match("^── Your Message ──$") then
      input_start = i + 1 -- Skip the separator and blank line
      break
    end
  end
  
  if not input_start then
    return
  end
  
  -- Extract message (skip first blank line, stop at footer)
  local message_lines = {}
  for i = input_start + 1, #all_lines do
    local line = all_lines[i]
    if line:match("^Press <CR>") or line == "" and i > input_start + 1 and all_lines[i+1] and all_lines[i+1]:match("^Press <CR>") then
      break
    end
    if line ~= "Type your message here..." then
      table.insert(message_lines, line)
    end
  end
  
  local message = table.concat(message_lines, "\n"):gsub("^%s+", ""):gsub("%s+$", "")
  
  if message == "" or message == "Type your message here..." then
    vim.notify("Please enter a message", vim.log.levels.WARN)
    return
  end
  
  -- Add to chat history
  table.insert(chat_history, { role = "user", content = message })
  
  -- Add loading indicator
  table.insert(chat_history, { role = "assistant", content = "⏳ Thinking..." })
  
  -- Clear input
  input_lines = {}
  
  -- Re-render
  M.render_ui()
  
  -- Send to bridge
  require("gpt-sidebar.bridge").send_message(message, function(response)
    -- Remove loading indicator
    table.remove(chat_history)
    
    -- Add actual response
    table.insert(chat_history, { role = "assistant", content = response })
    
    -- Re-render
    M.render_ui()
  end)
end

function M.clear_chat()
  chat_history = {}
  input_lines = {}
  M.render_ui()
  vim.notify("Started new chat", vim.log.levels.INFO)
end

function M.add_assistant_message(message)
  table.insert(chat_history, { role = "assistant", content = message })
  M.render_ui()
end

return M
