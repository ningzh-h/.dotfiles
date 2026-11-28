-- 键位：优先复刻 Vim 的手感，再补 Neovim 插件入口。
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local map = vim.keymap.set
local opts = { noremap = true, silent = true }

-- 视觉模式缩进后保持选择
map("v", "<", "<gv", opts)
map("v", ">", ">gv", opts)
map("v", "<Tab>", ">gv", opts)
map("v", "<S-Tab>", "<gv", opts)

-- 搜索高亮关闭
map("n", "<leader>/", ":nohlsearch<CR>", opts)

-- 快捷键速查
map("n", "<leader>?", function()
  require("config.cheatsheet").open()
end, { desc = "快捷键速查" })
vim.api.nvim_create_user_command("Cheatsheet", function()
  require("config.cheatsheet").open()
end, {})

-- ; 进入命令行
map("n", ";", ":", opts)

-- jk 退出插入
map("i", "jk", "<Esc>", opts)

-- U 重做
map("n", "U", "<C-r>", opts)

-- H/L 行首/行末（普通、可视、操作符等待）
map({ "n", "v", "o" }, "H", "^", opts)
map({ "n", "v", "o" }, "L", "$", opts)

-- 普通模式缩进
map("n", ">", ">>", opts)
map("n", "<", "<<", opts)

-- 窗口切换
map("n", "<C-h>", "<C-w>h", opts)
map("n", "<C-j>", "<C-w>j", opts)
map("n", "<C-k>", "<C-w>k", opts)
map("n", "<C-l>", "<C-w>l", opts)

-- 插入模式方向键
map("i", "<C-h>", "<Left>", opts)
map("i", "<C-j>", "<Down>", opts)
map("i", "<C-k>", "<Up>", opts)
map("i", "<C-l>", "<Right>", opts)

-- 加速滚动
map("n", "<C-e>", "2<C-e>", opts)
map("n", "<C-y>", "2<C-y>", opts)

-- 全选（不抢占插入模式的 Ctrl-z）
map({ "n", "v" }, "<C-z>", "ggvG$", opts)

-- 避免与 tmux 的前缀冲突
map("n", "<C-a>", "<Nop>", opts)
map("n", "<C-x>", "<Nop>", opts)

-- 下方新行
map("n", "<Space>j", "$a<CR><Esc>", opts)
map("i", "<C-o>", "<Esc>$a<CR>", opts)

-- 交换反引号与单引号
map("n", "`", "'", opts)
map("n", "'", "`", opts)

-- 不用方向键、不用 Q 进 Ex
map("n", "Q", "<Nop>", opts)
map({ "n", "v" }, "<Left>", "<Nop>", opts)
map({ "n", "v" }, "<Right>", "<Nop>", opts)
map({ "n", "v" }, "<Up>", "<Nop>", opts)
map({ "n", "v" }, "<Down>", "<Nop>", opts)

-- 文件树
map("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "文件树" })

-- Telescope
map("n", "<leader>ff", "<cmd>Telescope find_files<CR>", { desc = "查找文件" })
map("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", { desc = "全文搜索" })
map("n", "<leader>fb", "<cmd>Telescope buffers<CR>", { desc = "缓冲区" })
map("n", "<leader>fr", "<cmd>Telescope oldfiles<CR>", { desc = "最近文件" })
map("n", "<leader>fh", "<cmd>Telescope help_tags<CR>", { desc = "帮助" })
map("n", "<leader>fd", "<cmd>Telescope diagnostics<CR>", { desc = "诊断" })

-- 缓冲区
map("n", "<leader>bd", "<cmd>bdelete<CR>", { desc = "关闭缓冲区" })
map("n", "<leader>bn", "<cmd>BufferLineCycleNext<CR>", { desc = "下一个缓冲区" })
map("n", "<leader>bp", "<cmd>BufferLineCyclePrev<CR>", { desc = "上一个缓冲区" })

-- gitsigns：插件未加载时安全 no-op
local function gitsigns(fn)
  return function()
    local ok, gs = pcall(require, "gitsigns")
    if ok then
      gs[fn]()
    end
  end
end

map("n", "]h", gitsigns("next_hunk"), { desc = "下一个改动" })
map("n", "[h", gitsigns("prev_hunk"), { desc = "上一个改动" })
map("n", "<leader>hp", gitsigns("preview_hunk"), { desc = "预览改动" })
map("n", "<leader>hs", gitsigns("stage_hunk"), { desc = "暂存改动" })
map("n", "<leader>hr", gitsigns("reset_hunk"), { desc = "重置改动" })
map("n", "<leader>hb", gitsigns("blame_line"), { desc = "行 blame" })
