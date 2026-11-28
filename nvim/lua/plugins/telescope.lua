return {
  "nvim-telescope/telescope.nvim",
  cmd = "Telescope",
  dependencies = { "nvim-lua/plenary.nvim" },
  opts = {
    defaults = {
      file_ignore_patterns = { "node_modules", "%.git/" },
      mappings = {
        i = { ["<C-u>"] = false, ["<C-d>"] = false },
      },
    },
    pickers = {
      find_files = {
        hidden = true,
        find_command = {
          "fdfind",
          "--type",
          "f",
          "--hidden",
          "--exclude",
          ".git",
          "--exclude",
          "node_modules",
        },
      },
      buffers = { sort_lastused = true },
      oldfiles = { only_cwd = true },
    },
  },
}
