-- 快捷键速查：<leader>? 打开一个临时浮窗，q 或 Esc 关闭。
local M = {}

local lines = {
  "  Neovim 快捷键速查",
  "",
  "  基础",
  "    <Space>          leader",
  "    ;                :",
  "    jk               Esc（插入模式）",
  "    U                redo",
  "    H / L            行首 / 行尾",
  "    Ctrl-z           全选（普通/可视）",
  "    Ctrl-e / Ctrl-y  向下 / 向上滚动 2 行",
  "    > / <            缩进（保持选择）",
  "    Tab / S-Tab      可视模式缩进 / 反缩进",
  "    <Space>j         在下方新开一行",
  "    Ctrl-o           插入模式新开一行",
  "",
  "  窗口与编辑",
  "    Ctrl-h/j/k/l     窗口左/下/上/右",
  "    <Space>bd        关闭缓冲区",
  "    <Space>bn / bp   下一个 / 上一个缓冲区",
  "    gd               跳转到定义（LSP）",
  "    K                悬停文档（LSP）",
  "    <Space>ca        代码动作（LSP）",
  "    <Space>rn        重命名（LSP）",
  "    <Space>cd        诊断浮窗（LSP）",
  "",
  "  文件与搜索（Telescope）",
  "    <Space>e         文件树",
  "    <Space>ff        查找文件",
  "    <Space>fg        全文搜索",
  "    <Space>fb        缓冲区列表",
  "    <Space>fr        最近文件",
  "    <Space>fh        帮助标签",
  "    <Space>fd        诊断列表",
  "",
  "  Git（gitsigns）",
  "    ]h / [h          下一个 / 上一个改动",
  "    <Space>hp        预览改动",
  "    <Space>hs        暂存改动",
  "    <Space>hr        重置改动",
  "    <Space>hb        行 blame",
  "",
  "  Markdown / CSV",
  "    <Space>mp        切换 Markdown 渲染",
  "    <Space>mP        侧边预览",
  "    CSV 文件自动启用 rainbow_csv 高亮",
  "",
  "  Vim 习惯（Vim 与 Neovim 通用）",
  "    gj / gk          按显示行移动",
  "    %                跳转匹配括号",
  "    ciw / diw        改 / 删当前词",
  "    ys / cs / ds     添加 / 修改 / 删除包围（nvim-surround）",
  "",
  "  q 或 Esc 关闭本窗口",
}

function M.open()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = "markdown"

  local width = math.min(64, vim.o.columns - 4)
  local height = math.min(#lines, vim.o.lines - 4)
  local row = math.max(0, math.floor((vim.o.lines - height) / 2) - 1)
  local col = math.max(0, math.floor((vim.o.columns - width) / 2))

  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded",
    title = " 快捷键 ",
    title_pos = "center",
  })

  local function close()
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end
  vim.keymap.set("n", "q", close, { buffer = buf, nowait = true, silent = true })
  vim.keymap.set("n", "<Esc>", close, { buffer = buf, nowait = true, silent = true })
end

return M
