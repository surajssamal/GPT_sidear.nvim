-- Bridge Module - Communicates with Python browser automation
local M = {}
local uv = vim.loop
local api = vim.api

-- Bridge state
local bridge_handle = nil
local bridge_stdin = nil
local bridge_stdout = nil
local message_callbacks = {}
local message_id = 0

-- Get the path to the Python script
local function get_script_path()
  local script_dir = vim.fn.fnamemodify(debug.getinfo(1).source:sub(2), ":h:h:h")
  return script_dir .. "/python/bridge.py"
end

function M.start()
  if bridge_handle then
    return -- Already running
  end
  
  local script_path = get_script_path()
  
  -- Check if Python script exists
  if vim.fn.filereadable(script_path) ~= 1 then
    vim.notify("GPT Sidebar: Bridge script not found at " .. script_path, vim.log.levels.ERROR)
    return
  end
  
  -- Start the Python bridge process
  bridge_stdin = uv.new_pipe(false)
  bridge_stdout = uv.new_pipe(false)
  
  local stderr = uv.new_pipe(false)
  
  bridge_handle = uv.spawn("python3", {
    args = { script_path },
    stdio = { bridge_stdin, bridge_stdout, stderr },
  }, function(code, signal)
    bridge_handle = nil
    bridge_stdin = nil
    bridge_stdout = nil
    if code ~= 0 then
      vim.schedule(function()
        vim.notify("GPT Sidebar bridge exited with code " .. code, vim.log.levels.ERROR)
      end)
    end
  end)
  
  if not bridge_handle then
    vim.notify("Failed to start GPT Sidebar bridge", vim.log.levels.ERROR)
    return
  end
  
  -- Read responses
  bridge_stdout:read_start(function(err, data)
    if err then
      vim.schedule(function()
        vim.notify("Bridge error: " .. err, vim.log.levels.ERROR)
      end)
    elseif data then
      vim.schedule(function()
        M.handle_response(data)
      end)
    end
  end)
  
  -- Read errors
  stderr:read_start(function(err, data)
    if data then
      vim.schedule(function()
        vim.notify("Bridge stderr: " .. data, vim.log.levels.WARN)
      end)
    end
  end)
end

function M.stop()
  if bridge_handle then
    bridge_handle:kill(15) -- SIGTERM
    bridge_handle = nil
  end
end

function M.send_command(command, params, callback)
  if not bridge_handle then
    M.start()
    -- Wait a bit for bridge to start
    vim.defer_fn(function()
      M.send_command(command, params, callback)
    end, 500)
    return
  end
  
  message_id = message_id + 1
  local msg = {
    id = message_id,
    command = command,
    params = params,
  }
  
  if callback then
    message_callbacks[message_id] = callback
  end
  
  local json_msg = vim.fn.json_encode(msg) .. "\n"
  bridge_stdin:write(json_msg)
end

function M.handle_response(data)
  -- Handle multiple JSON messages
  for line in data:gmatch("[^\n]+") do
    local ok, response = pcall(vim.fn.json_decode, line)
    if ok and response then
      if response.id and message_callbacks[response.id] then
        local callback = message_callbacks[response.id]
        message_callbacks[response.id] = nil
        
        if response.error then
          vim.notify("GPT Error: " .. response.error, vim.log.levels.ERROR)
          callback(nil, response.error)
        else
          callback(response.result)
        end
      elseif response.event then
        M.handle_event(response)
      end
    end
  end
end

function M.handle_event(event)
  if event.event == "log" then
    print("GPT Bridge: " .. event.message)
  elseif event.event == "error" then
    vim.notify("GPT Bridge Error: " .. event.message, vim.log.levels.ERROR)
  end
end

function M.init_browser()
  M.send_command("init_browser", {
    url = require("gpt-sidebar").config.gpt_url
  }, function(result, err)
    if err then
      vim.notify("Failed to initialize browser: " .. err, vim.log.levels.ERROR)
    else
      vim.notify("Browser initialized", vim.log.levels.INFO)
    end
  end)
end

function M.send_message(message, callback)
  M.send_command("send_message", {
    message = message
  }, function(result, err)
    if err then
      callback("Error: " .. err)
    else
      callback(result.response or "No response received")
    end
  end)
end

function M.new_chat()
  M.send_command("new_chat", {}, function(result, err)
    if err then
      vim.notify("Failed to start new chat: " .. err, vim.log.levels.ERROR)
    else
      vim.notify("Started new chat", vim.log.levels.INFO)
    end
  end)
end

-- Clean up on exit
vim.api.nvim_create_autocmd("VimLeavePre", {
  callback = function()
    M.stop()
  end,
})

return M
