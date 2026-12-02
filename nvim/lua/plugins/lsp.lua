return {
  { "neovim/nvim-lspconfig", lazy = false },
  {
    "mason-org/mason.nvim",
    cmd = "Mason",
    opts = {
      ui = { border = "rounded" },
      max_concurrent_installers = 4,
    },
  },
  {
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
    opts = {
      ensure_installed = {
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
        "rust_analyzer",
      },
      automatic_enable = true,
    },
  },
}
