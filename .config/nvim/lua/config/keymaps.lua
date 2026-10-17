local map = vim.keymap.set

map("n", "<leader>w", "<cmd>silent! w<cr>", { desc = "Salvar arquivo", silent = true })
map("n", "<leader>q", "<cmd>q<cr>", { desc = "Fechar janela", silent = true })

map("n", "<C-h>", "<C-w>h", { desc = "Janela esquerda" })
map("n", "<C-j>", "<C-w>j", { desc = "Janela inferior" })
map("n", "<C-k>", "<C-w>k", { desc = "Janela superior" })
map("n", "<C-l>", "<C-w>l", { desc = "Janela direita" })

map("v", "<A-j>", ":m '>+1<cr>gv=gv", { desc = "Mover linha para baixo" })
map("v", "<A-k>", ":m '<-2<cr>gv=gv", { desc = "Mover linha para cima" })
map("v", "<", "<gv")
map("v", ">", ">gv")
map("n", "<Esc>", "<cmd>nohlsearch<cr>")
