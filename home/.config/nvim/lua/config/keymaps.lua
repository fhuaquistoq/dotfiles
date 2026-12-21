-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set

-- Latam keyboard friendly: [ ] need AltGr, so give buffers easier keys
map("n", "<Tab>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<S-Tab>", "<cmd>bprevious<cr>", { desc = "Prev buffer" })
map("n", "<leader>x", "<cmd>bdelete<cr>", { desc = "Close buffer" })

-- Home-row access to command mode (ñ sits where ; is on US)
map({ "n", "v" }, "ñ", ":", { desc = "Command mode" })

-- Quick save / quit / escape
map({ "n", "i", "v" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save file" })
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Save" })
map("n", "<leader>q", "<cmd>q<cr>", { desc = "Quit window" })
map("i", "jk", "<esc>", { desc = "Escape" })
map("n", "<esc>", "<cmd>nohlsearch<cr><esc>", { desc = "Clear search highlight" })

-- Splits
map("n", "<leader>|", "<cmd>vsplit<cr>", { desc = "Split right" })
map("n", "<leader>-", "<cmd>split<cr>", { desc = "Split below" })

-- Keep selection when indenting; center on jumps
map("v", "<", "<gv")
map("v", ">", ">gv")
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")

-- Files / search (VS Code-like)
map("n", "<C-p>", function() LazyVim.pick("files")() end, { desc = "Find files" })
map("n", "<C-e>", "<cmd>Neotree toggle<cr>", { desc = "File explorer" })
