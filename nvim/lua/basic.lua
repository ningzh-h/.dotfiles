---------- 功能设置 ----------
-- 编码设置
vim.g.encoding = "UTF-8"
vim.o.fileencoding = "UTF-8"

-- 缩进设置
vim.o.tabstop = 4
vim.bo.tabstop = 4
vim.o.softtabstop = 4
vim.o.shiftround = true
vim.o.shiftwidth = 4
vim.bo.shiftwidth = 4            -- >> 与 << 移动长度
vim.o.expandtab = true
vim.bo.expandtab = true          -- 4 空格代替缩进符

-- 搜索设置
vim.o.ignorecase = true          -- 大小写不敏感
vim.o.smartcase = true           -- 智能搜索, 即包含大写才对大小写敏感
vim.o.hlsearch = false          -- 搜索取消高亮
vim.o.incsearch = true

-- 其他设置
vim.o.autoindent = true
vim.bo.autoindent = true
vim.o.smartindent = true         -- 新行对齐当前行
vim.o.autoread = true
vim.bo.autoread = true           -- 自动加载外部修改
vim.o.hidden = true              -- 允许隐藏被修改过的 buffer
vim.o.mouse = "a"                -- 支持鼠标
vim.o.backup = false
vim.writebackup = false
vim.o.swapfile = false           -- 禁止创建备份文件
vim.g.completeopt = "menu,menuone,noselect,noinsert"
                                 -- 自动补全不自动选中


---------- 界面设置 ----------
-- 显示行号
vim.wo.number = true             -- 显示行号
vim.wo.relativenumber = true     -- 显示相对行号

-- 行列设置
vim.wo.cursorline = true         -- 高亮所在行
vim.wo.signcolumn = "yes"        -- 左侧图标指示线
vim.wo.colorcolumn = "160"       -- 右侧参考线

-- 样式
vim.o.background = "dark"
vim.o.termguicolors = true
vim.opt.termguicolors = true

-- 不可见字符显示
vim.o.list = false
vim.o.listchars = "space:·,tab:>-"

-- 其他设置
vim.o.cmdheight = 1              -- 命令模式行高
vim.wo.wrap = false              -- 禁止折叠
vim.o.whichwrap = ">,<,[,]"      -- 行首尾左右可换行
vim.o.pumheight = 10
vim.o.clipboard = "unnamedplus"  -- 补全显示 10 行

vim.o.wildmenu = true
vim.o.shortmess = vim.o.shortmess .. "c"

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
