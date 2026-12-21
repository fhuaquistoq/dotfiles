-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Intelephense runs on Node.js and does not require the PHP CLI.
vim.g.lazyvim_php_lsp = "intelephense"

local opt = vim.opt
opt.clipboard = "unnamedplus" -- system clipboard (wl-clipboard)
opt.relativenumber = true
opt.scrolloff = 8
opt.wrap = true
opt.linebreak = true
opt.confirm = true
opt.timeoutlen = 300
