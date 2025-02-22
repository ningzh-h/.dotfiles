---------- 键位设置 ----------
local opt = {noremap = true, silent = true}

-- Leader 键改为空格
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Visual 模式下缩进代码
vim.keymap.set("v", "<", "<gv", opt)
vim.keymap.set("v", ">", ">gv", opt)

-- 去除搜索高亮
vim.keymap.set("n", "<leader>/", ":nohls<CR>")

-- ; 改为 :
vim.keymap.set("n", ";", ":", opt)

-- jk 替换 Esc (CapsLk)
vim.keymap.set("i", "jk", "<Esc>", opt)

-- 将 U 重新映射为 Ctrl-r 以重做
vim.keymap.set("n", "U", "<C-r>", opt)

-- > => >>  < => <<
vim.keymap.set("n", ">", ">>", opt)
vim.keymap.set("n", "<", "<<", opt)

-- H => ^ 切换至行首
-- L => $ 切换至行末
vim.keymap.set("n", "H", "^", opt)
vim.keymap.set("n", "L", "$", opt)

---- 快捷键 ----
-- Ctrl+h/l 左右切换标签
vim.keymap.set("n", "<C-h>", ":BufferLineCyclePrev<CR>", opt)
vim.keymap.set("n", "<C-l>", ":BufferLineCycleNext<CR>", opt)

-- Ctrl-B 打开侧边文件树
vim.keymap.set("n", "<C-b>", ":NvimTreeToggle<CR>", opt)
vim.keymap.set("i", "<C-b>", ":NvimTreeToggle<CR>", opt)
vim.keymap.set("v", "<C-b>", ":NvimTreeToggle<CR>", opt)

-- Ctrl-x & Leader-q 关闭标签
vim.keymap.set("n", "<C-x>", ":bdelete<CR>", opt)
vim.keymap.set("n", "<leader>q", ":bdelete<CR>", opt)

-- Ctrl-f 查找文件
vim.keymap.set("n", "<C-f>", ":Telescope find_files<CR>", opt)

-- Ctrl-z 全选
vim.keymap.set("n", "<C-z>", "ggvG$", opt)
vim.keymap.set("i", "<C-z>", "ggvG$", opt)
vim.keymap.set("v", "<C-z>", "ggvG$", opt)

-- Ctrl-o 插入模式下加一行 Space-o 普通模式上加一行
vim.keymap.set("i", "<C-o>", "<Esc>o", opt)
vim.keymap.set("n", "<Space>o", "o<Esc>", opt)

-- Ctrl-h/j/k/l 在插入模式下移动光标
vim.keymap.set("i", "<C-h>", "<Left>", opt)
vim.keymap.set("i", "<C-j>", "<Down>", opt)
vim.keymap.set("i", "<C-k>", "<Up>", opt)
vim.keymap.set("i", "<C-l>", "<Right>", opt)
