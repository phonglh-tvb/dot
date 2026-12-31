-- Neovim 0.12 thuần: plugin do vim.pack quản lý, không dùng NvChad hay plugin giao diện của nó
vim.g.mapleader = " "

require "options"
require "plugins"
require "autocmds"

vim.schedule(function()
  require "mappings"
end)
