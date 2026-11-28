-- Neovim 启动入口：先基础设置，再插件与 LSP。
require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.lazy")

-- lazy 可能重写 runtimepath；把本配置目录补回来，保证之后的模块可加载。
local config_root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:gsub("^@", ""), ":p:h")
vim.opt.rtp:append(config_root)
require("config.lsp")
