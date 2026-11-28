return {
  "nvim-tree/nvim-tree.lua",
  cmd = { "NvimTreeToggle", "NvimTreeOpen", "NvimTreeFocus", "NvimTreeFindFile" },
  dependencies = { "nvim-tree/nvim-web-devicons" },
  opts = {
    disable_netrw = true,
    hijack_netrw = true,
    view = { width = 30, side = "left" },
    renderer = {
      group_empty = true,
      indent_markers = { enable = true },
    },
    filters = { dotfiles = false },
    git = { enable = true, ignore = false },
    update_focused_file = { enable = true, update_root = false },
    actions = { open_file = { quit_on_open = false } },
  },
}
