-- GPT Sidebar Main Module
local M = {}

-- Default configuration
M.config = {
  -- Sidebar settings
  width = 50,
  position = "right", -- "left" or "right"
  
  -- Browser settings
  gpt_url = "https://huggingface.co/chat/", -- Free GPT service
  auto_open_browser = true,
  
  -- Keybindings
  toggle_key = "<leader>gt",
  send_key = "<CR>",
  new_chat_key = "<leader>gn",
  close_key = "q",
}

-- Plugin state
M.state = {
  sidebar_buf = nil,
  sidebar_win = nil,
  bridge_job = nil,
  is_open = false,
}

function M.setup(opts)
  -- Merge user config with defaults
  if opts then
    M.config = vim.tbl_deep_extend("force", M.config, opts)
  end
  
  -- Set up commands
  vim.api.nvim_create_user_command("GPTSidebarToggle", function()
    require("gpt-sidebar").toggle()
  end, {})
  
  vim.api.nvim_create_user_command("GPTSidebarOpen", function()
    require("gpt-sidebar").open()
  end, {})
  
  vim.api.nvim_create_user_command("GPTSidebarClose", function()
    require("gpt-sidebar").close()
  end, {})
  
  vim.api.nvim_create_user_command("GPTSidebarSend", function()
    require("gpt-sidebar").send_message()
  end, {})
  
  vim.api.nvim_create_user_command("GPTSidebarNewChat", function()
    require("gpt-sidebar").new_chat()
  end, {})
  
  -- Set up keybindings
  if M.config.toggle_key then
    vim.keymap.set("n", M.config.toggle_key, function()
      require("gpt-sidebar").toggle()
    end, { desc = "Toggle GPT Sidebar" })
  end
  
  -- Start the bridge
  require("gpt-sidebar.bridge").start()
end

function M.toggle()
  if M.state.is_open then
    M.close()
  else
    M.open()
  end
end

function M.open()
  if M.state.is_open then
    return
  end
  
  require("gpt-sidebar.ui").create_sidebar()
  M.state.is_open = true
  
  -- Initialize browser if needed
  if M.config.auto_open_browser then
    require("gpt-sidebar.bridge").init_browser()
  end
end

function M.close()
  if not M.state.is_open then
    return
  end
  
  require("gpt-sidebar.ui").close_sidebar()
  M.state.is_open = false
end

function M.send_message()
  require("gpt-sidebar.ui").send_current_message()
end

function M.new_chat()
  require("gpt-sidebar.bridge").new_chat()
  require("gpt-sidebar.ui").clear_chat()
end

return M
