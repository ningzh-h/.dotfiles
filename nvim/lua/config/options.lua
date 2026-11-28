-- 基础选项：稳定、安静、适合终端开发。
local opt = vim.opt

vim.g.have_nerd_font = true
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- 行号与光标
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes:2"
opt.colorcolumn = "120"

-- 编辑体验
opt.mouse = "a"
opt.clipboard = "unnamedplus"
opt.breakindent = true
opt.undofile = true
local undodir = vim.fn.stdpath("state") .. "/undo"
opt.undodir = undodir
vim.fn.mkdir(undodir, "p")
opt.backup = false
opt.writebackup = false
opt.swapfile = false
opt.confirm = true
opt.updatetime = 250
opt.timeoutlen = 400

-- 搜索
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true
opt.inccommand = "split"

-- 缩进
opt.expandtab = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.softtabstop = 4
opt.shiftround = true
opt.autoindent = true
opt.smartindent = true
opt.copyindent = true
opt.smarttab = true

-- 窗口与界面
opt.splitright = true
opt.splitbelow = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.laststatus = 3
opt.showmode = false
opt.showcmd = true
opt.cmdheight = 0
opt.pumheight = 12
opt.winborder = "rounded"
opt.winblend = 8
opt.pumblend = 8
opt.smoothscroll = false
opt.termguicolors = true
opt.background = "dark"
opt.fillchars = { eob = " ", fold = " ", diff = "╱" }
opt.list = false
opt.listchars = { space = "·", tab = ">-", trail = "·", nbsp = "␣" }

-- 其他
opt.title = true
opt.errorbells = false
opt.visualbell = true
opt.backspace = "indent,eol,start"
opt.fileencoding = "utf-8"
opt.helplang = "cn"
opt.ruler = true
opt.showmatch = true
opt.matchtime = 2
opt.wildmenu = true
opt.wildignore = "*.o,*.obj,*.pyc,*.class,*.swp,*.swo,*.zip,*.tar,*.gz"
opt.completeopt = "menu,menuone,noselect"
opt.textwidth = 0
opt.formatoptions:remove({ "t" })
opt.whichwrap:append("<>[]hl")
opt.shortmess:append("c")
opt.autoread = true
opt.hidden = true
local backupdir = vim.fn.stdpath("state") .. "/backup"
opt.backupdir = backupdir
vim.fn.mkdir(backupdir, "p")

-- 让 colorscheme 之前不闪白
vim.cmd([[set t_Co=256]])
vim.loader.enable()
