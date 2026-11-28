return {
  "MeanderingProgrammer/render-markdown.nvim",
  ft = "markdown",
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons",
  },
  keys = {
    { "<leader>mp", "<cmd>RenderMarkdown toggle<CR>", ft = "markdown", desc = "Markdown 渲染开关" },
    { "<leader>mP", "<cmd>RenderMarkdown preview<CR>", ft = "markdown", desc = "Markdown 侧边预览" },
  },
  opts = {
    render_modes = { "n", "c", "t" },
    max_file_size = 10.0,
    debounce = 100,
    latex = { enabled = false },
    heading = { sign = false },
    anti_conceal = { enabled = true },
  },
}
