-- lazy.nvim 引导：只保留必要选项，不让检查器在后台打扰。
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
local uv = vim.uv or vim.loop

if not uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.notify("lazy.nvim 克隆失败，请检查 GitHub 网络/代理", vim.log.levels.ERROR)
    return
  end
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({ import = "plugins" }, {
  install = { colorscheme = { "catppuccin-frappe", "habamax" } },
  checker = { enabled = false },
  change_detection = { notify = false },
  -- 不使用 luarocks；避免 hererocks 检查在 checkhealth / 启动时产生噪音。
  rocks = { enabled = false },
  ui = { border = "rounded" },
  performance = {
    rtp = {
      disabled_plugins = {
        "gzip",
        "matchit",
        "matchparen",
        "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
