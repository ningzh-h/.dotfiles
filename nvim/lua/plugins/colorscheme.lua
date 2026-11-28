return {
  "catppuccin/nvim",
  name = "catppuccin",
  priority = 1000,
  lazy = false,
  opts = {
    flavour = "frappe",
    background = { light = "latte", dark = "frappe" },
    transparent_background = true,
    term_colors = true,
    float = { transparent = true, solid = false },
    dim_inactive = { enabled = true, shade = "dark", percentage = 0.12 },
    styles = {
      comments = { "italic" },
      conditionals = { "italic" },
      keywords = { "italic" },
    },
  },
  config = function(_, opts)
    require("catppuccin").setup(opts)
    vim.cmd.colorscheme("catppuccin-frappe")
  end,
}
