-- LSP：使用 Neovim 0.11 的 vim.lsp.config / vim.lsp.enable。
vim.diagnostic.config({
  virtual_text = { spacing = 4, prefix = "●" },
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = { border = "rounded", source = true },
})

-- Mason 的 bin 目录是 LSP 可执行文件的实际位置。Mason 本身是懒加载的
-- （cmd/event），但 vim.lsp.enable 在启动时就会检查 cmd，所以这里提前把
-- 目录加入 PATH，避免 checkhealth 误报 “not executable”。
local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
if vim.fn.isdirectory(mason_bin) == 1 and not vim.env.PATH:find(mason_bin, 1, true) then
  vim.env.PATH = mason_bin .. ":" .. vim.env.PATH
end

local servers = {
  "pyright",
  "ruff",
  "lua_ls",
  "ts_ls",
  "cssls",
  "html",
  "jsonls",
  "bashls",
  "vimls",
}

-- Flutter SDK 未安装时不启用 dartls；装好后自动加入。
if vim.fn.executable("dart") == 1 then
  table.insert(servers, "dartls")
end

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      diagnostics = { globals = { "vim" } },
      workspace = { checkThirdParty = false },
      telemetry = { enable = false },
    },
  },
})

vim.lsp.config("pyright", {
  settings = {
    python = {
      analysis = {
        typeCheckingMode = "basic",
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
      },
    },
  },
})

vim.lsp.config("ruff", {
  settings = {
    ruff = {
      lineLength = 120,
    },
  },
})

vim.lsp.enable(servers)

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
  callback = function(args)
    local buf = args.buf
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, silent = true, desc = desc })
    end

    map("n", "gd", vim.lsp.buf.definition, "跳转定义")
    map("n", "gI", vim.lsp.buf.implementation, "跳转实现")
    map("n", "gr", vim.lsp.buf.references, "查找引用")
    map("n", "K", vim.lsp.buf.hover, "悬浮文档")
    map("n", "<leader>ca", vim.lsp.buf.code_action, "代码操作")
    map("n", "<leader>rn", vim.lsp.buf.rename, "重命名")
    map("n", "<leader>cd", vim.diagnostic.open_float, "行诊断")
    map("n", "[d", function()
      vim.diagnostic.goto_prev({ border = "rounded" })
    end, "上一个诊断")
    map("n", "]d", function()
      vim.diagnostic.goto_next({ border = "rounded" })
    end, "下一个诊断")
  end,
})
