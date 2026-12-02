-- LSP：使用 Neovim 0.11 的 vim.lsp.config / vim.lsp.enable。
vim.diagnostic.config({
  virtual_text = { spacing = 4, prefix = "●" },
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = { border = "rounded", source = true },
})

-- LSP 可执行文件的查找路径。Mason 本身是懒加载的（cmd/event），但
-- vim.lsp.enable 在启动时就会检查 cmd，所以这里提前加入 PATH，避免
-- checkhealth 误报 “not executable”。
-- 另外补上 ~/.cargo/bin：Rust 工具链和 rust-analyzer 常装在这里，
-- 而 Neovim 从桌面启动时通常没有宿主的 shell PATH。
-- 注意顺序：靠后的 prepend 会排在更前面。Mason 放最后，让
-- rust-analyzer / texlab 等优先用 Mason 的独立二进制；~/.cargo/bin
-- 里的 rust-analyzer 只是 rustup 的代理，没装组件时会直接报错。
local extra_paths = {
  vim.fn.expand("~/.cargo/bin"),
  vim.fn.stdpath("data") .. "/mason/bin",
}

-- Mason 里的 ts_ls / cssls / html / jsonls / astro-ls 都是 node 脚本的
-- 启动器。从桌面启动的 Neovim 往往拿不到 nvm 的 node，所以这里补一条：
-- 只有在 PATH 里找不到 node 时，才去 ~/.nvm 里挑最新版本。
if vim.fn.executable("node") == 0 then
  local vers = vim.fn.glob("~/.nvm/versions/node/*", false, true)
  if #vers > 0 then
    table.sort(vers)
    table.insert(extra_paths, vers[#vers] .. "/bin")
  end
end

for _, dir in ipairs(extra_paths) do
  if vim.fn.isdirectory(dir) == 1 and not vim.env.PATH:find(dir, 1, true) then
    vim.env.PATH = dir .. ":" .. vim.env.PATH
  end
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
  "texlab",
  "clangd",
  "astro",
}

-- 按工具链是否存在决定是否启用：缺 SDK 时不报错，装好后自动接上。
-- dartls 需要 Flutter/Dart SDK；rust_analyzer 的 root_dir 逻辑要求 cargo。
if vim.fn.executable("dart") == 1 then
  table.insert(servers, "dartls")
end
if vim.fn.executable("cargo") == 1 then
  table.insert(servers, "rust_analyzer")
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

vim.lsp.config("texlab", {
  settings = {
    texlab = {
      build = {
        executable = "latexmk",
        args = { "-pdf", "-interaction=nonstopmode", "-synctex=1", "%f" },
        forwardSearchAfter = false,
        onSave = false,
      },
      chktex = { onOpenAndSave = false, onEdit = false },
      diagnosticsDelay = 300,
    },
  },
})

vim.lsp.config("rust_analyzer", {
  settings = {
    ["rust-analyzer"] = {
      cargo = { allFeatures = true },
      checkOnSave = false,
      inlayHints = {
        bindingModeHints = { enable = false },
        closureReturnTypeHints = { enable = "never" },
        lifetimeElisionHints = { enable = "never" },
      },
    },
  },
})

vim.lsp.config("clangd", {
  settings = {}, -- clangd 靠 compile_commands.json，不需要额外设置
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
