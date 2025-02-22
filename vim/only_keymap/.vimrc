set nocompatible                  " 与 vi 不兼容，必须放在第一个
                                  " 否则会影响后面的设置
set relativenumber                " 相对行号

" 解绑 Q 键，防止进入 Ex 模式
nmap Q <Nop>

" 不使用上下左右而用 h/j/k/l, 慢慢习惯 Vim 吧哈哈
nnoremap <Left> <Nop>
nnoremap <Right> <Nop>
nnoremap <Up> <Nop>
nnoremap <Down> <Nop>

" 插入模式下用 Ctrl-h/j/k/l 移动光标, 免得打括号之后老是要用方向键很麻烦
inoremap <C-h> <Left>
inoremap <C-j> <Down>
inoremap <C-k> <Up>
inoremap <C-l> <Right>

" H -> ^ 以切换至行首
" L -> $ 以切换至行末
map H ^
map L $

" 按屏幕上的行上下跳动
" 会造成k空行上不去的问题, 且已设置为不换行, 故不再使用
"nnoremap k gk
"nnoremap j gj
"nnoremap gk k
"nnoremap gj j

" ; -> : 以省略 Shift 进入命令模式
nnoremap ; :

" 分屏窗口移动
map <C-h> <C-W>h
map <C-j> <C-W>j
map <C-k> <C-W>k
map <C-l> <C-W>l

" jk 替换 Esc (CapsLk)
inoremap jk <Esc>

" 加速滚动
nnoremap <C-e> 2<C-e>
nnoremap <C-y> 2<C-y>

" 去掉搜索高亮
noremap <leader>/ :nohls<CR>

" Ctrl-z 强制暂停太讨厌，改成全选(嘻嘻)
nnoremap <C-z> ggvG$

" 将 U 重新映射为 Ctrl-r，方便重做
nnoremap U <C-r>

" 交换 ` 与 '
nnoremap ` '
nnoremap ' `

" 解绑自增自减避免与 tmux 重复
nmap <C-a> <Nop>
nmap <C-x> <Nop>

" 选中时 Tab 键增加缩进
" Shift-Tab 减少缩进
vnoremap <Tab> >
vnoremap <S-Tab> <
nnoremap > >>
nnoremap < <<

" 普通模式 Space-j 下加一行
" 插入模式 Ctrl-O 下加一行
nnoremap <Space>j $a<CR><Esc>
inoremap <C-o> <Esc>$a<CR>

" 逗号映射成 leader
" nnoremap , \
let mapleader=" "
map <Leader><Leader>h <Plug>(easymotion-linebackward)
map <Leader><Leader>l <Plug>(easymotion-lineforward)
