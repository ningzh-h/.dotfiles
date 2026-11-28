-- 自动命令：文件类型缩进、外部修改检查、yank 高亮、回到上次位置。
local aug = vim.api.nvim_create_augroup("UserConfig", { clear = true })

-- 空闲时不保留命令行空白行；进入命令行时临时展开一行，退出后收起。
vim.api.nvim_create_autocmd("CmdlineEnter", {
  group = aug,
  callback = function()
    vim.o.cmdheight = 1
  end,
})

vim.api.nvim_create_autocmd("CmdlineLeave", {
  group = aug,
  callback = function()
    vim.o.cmdheight = 0
  end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
  group = aug,
  callback = function()
    if vim.hl and vim.hl.on_yank then
      vim.hl.on_yank({ higroup = "IncSearch", timeout = 150 })
    else
      vim.highlight.on_yank({ higroup = "IncSearch", timeout = 150 })
    end
  end,
})

vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "BufEnter" }, {
  group = aug,
  command = "checktime",
})

vim.api.nvim_create_autocmd("FileType", {
  group = aug,
  pattern = { "javascript", "typescript", "tsx", "html", "css", "json", "yaml", "dart" },
  callback = function()
    vim.opt_local.tabstop = 2
    vim.opt_local.softtabstop = 2
    vim.opt_local.shiftwidth = 2
    vim.opt_local.expandtab = true
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = aug,
  pattern = { "python", "lua", "sh", "vim" },
  callback = function()
    vim.opt_local.tabstop = 4
    vim.opt_local.softtabstop = 4
    vim.opt_local.shiftwidth = 4
    vim.opt_local.expandtab = true
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = aug,
  pattern = { "make" },
  callback = function()
    vim.opt_local.expandtab = false
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = aug,
  pattern = { "markdown" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.conceallevel = 2
  end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
  group = aug,
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local line_count = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= line_count then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})
