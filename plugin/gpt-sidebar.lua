-- GPT Sidebar Plugin
-- Main plugin entry point

if vim.g.loaded_gpt_sidebar then
  return
end
vim.g.loaded_gpt_sidebar = 1

-- Initialize the plugin
require('gpt-sidebar').setup()
