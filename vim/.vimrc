""""""""""""""""""""""""""""""""""""""""""""""""
"              < Vim 设置 >                    "
"        终端单文件编辑：够用、熟悉、无插件      "
""""""""""""""""""""""""""""""""""""""""""""""""
set nocompatible                  " 与 vi 不兼容，必须放在第一个

" 本文件可能通过 ~/.vimrc 符号链接加载；把仓库里的 colors/ 加入 runtimepath。
let s:vim_rc = resolve(expand('<sfile>:p'))
let s:vim_dir = fnamemodify(s:vim_rc, ':h')
if isdirectory(s:vim_dir . '/colors')
  execute 'set runtimepath^=' . fnameescape(s:vim_dir)
endif

""""""""""""""""""""""""""""""""""""""""""""""""
"              < UI 设置 >                     "
""""""""""""""""""""""""""""""""""""""""""""""""
syntax on                         " 启用语法高亮
set shortmess+=I                  " 关闭启动援助提示
set autoread                      " 文件被外部修改时自动载入
set number                        " 显示行号
set relativenumber                " 显示相对行号
set laststatus=2                  " 始终显示状态栏
set showcmd                       " 显示未完成的命令
set showmode                      " 显示当前模式（无 lightline）
set showmatch                     " 高亮匹配括号
set matchtime=2                   " 匹配括号闪烁时间
set cursorline                    " 突出当前行
set cursorcolumn                  " 突出当前列
set wildmenu                      " 命令行补全菜单
set textwidth=80                   " gq 格式化宽度
set formatoptions-=t              " 但不要自动折行
set t_Co=256                      " 终端 256 色
if has('termguicolors')
  set termguicolors               " 终端支持真彩色时启用
endif
set background=dark
colorscheme catppuccin_frappe      " 与 Konsole/Neovim 同一套 Frappé
set guifont=Hack\ Nerd\ Font\ Mono\ 11

filetype on
filetype plugin indent on

" 插入模式用绝对行号，退出后恢复相对行号
autocmd InsertEnter * :set norelativenumber number
autocmd InsertLeave * :set relativenumber

function! NumberToggle()
    if(&relativenumber == 1)
        set norelativenumber number
    else
        set relativenumber
    endif
endfunc

""""""""""""""""""""""""""""""""""""""""""""""""
"              < 功能设置 >                    "
""""""""""""""""""""""""""""""""""""""""""""""""
set backspace=indent,eol,start    " 插入模式允许退格跨缩进/行首
set nowrap                        " 不自动换行
set title                         " 终端标题显示文件名
set hidden                        " 允许隐藏未保存缓冲区
set noerrorbells visualbell t_vb= " 禁用蜂鸣
set mouse+=a                      " 启用鼠标
set mousemodel=popup              " 右键弹出菜单
set autowrite                     " 切换缓冲区时自动保存
set history=1000                  " 命令/搜索历史
set undolevels=1000               " 多级撤销

" 持久化撤销
if has('persistent_undo')
    let s:undo_dir = expand('~/.vim/undo')
    if !isdirectory(s:undo_dir)
        call mkdir(s:undo_dir, 'p')
    endif
    let &undodir = s:undo_dir . '//'
    set undofile
endif

" 搜索
set ignorecase
set smartcase
set showmatch
set hlsearch
set incsearch

" 缩进
set tabstop=4
set softtabstop=4
set shiftwidth=4
set autoindent
set copyindent
set shiftround
set smarttab
set expandtab
set ai

""""""""""""""""""""""""""""""""""""""""""""""""
"              < 编码格式 >                    "
""""""""""""""""""""""""""""""""""""""""""""""""
set encoding=utf-8
set fileencodings=utf-8,cp936,gb18030,big5,euc-jp,euc-kr,latin1
set helplang=cn
set termencoding=utf-8

""""""""""""""""""""""""""""""""""""""""""""""""
"              < 键位映射 >                    "
""""""""""""""""""""""""""""""""""""""""""""""""
let mapleader=" "

nmap Q <Nop>
nnoremap <Left> <Nop>
nnoremap <Right> <Nop>
nnoremap <Up> <Nop>
nnoremap <Down> <Nop>

" 插入模式用 Ctrl-h/j/k/l 移动光标
inoremap <C-h> <Left>
inoremap <C-j> <Down>
inoremap <C-k> <Up>
inoremap <C-l> <Right>

" H/L 行首/行末
map H ^
map L $

" ; 进入命令行
nnoremap ; :

" 分屏窗口移动
map <C-h> <C-W>h
map <C-j> <C-W>j
map <C-k> <C-W>k
map <C-l> <C-W>l

" jk 退出插入
inoremap jk <Esc>

" 加速滚动
nnoremap <C-e> 2<C-e>
nnoremap <C-y> 2<C-y>

" 关闭搜索高亮
noremap <leader>/ :nohlsearch<CR>

" Ctrl-z 改为全选，避免终端挂起
nnoremap <C-z> ggvG$

" U 重做
nnoremap U <C-r>

" 交换反引号与单引号
nnoremap ` '
nnoremap ' `

" 避免与 tmux 前缀冲突
nmap <C-a> <Nop>
nmap <C-x> <Nop>

" 可视化模式缩进
vnoremap <Tab> >
vnoremap <S-Tab> <
nnoremap > >>
nnoremap < <<

" 普通模式 Space-j 下加一行；插入模式 Ctrl-O 下加一行
nnoremap <Space>j $a<CR><Esc>
inoremap <C-o> <Esc>$a<CR>

" F1 切换相对/绝对行号
nnoremap <F1> :call NumberToggle()<CR>

function! HideNumber()
    if(&relativenumber == &number)
        set relativenumber! number!
    elseif(&number)
        set number!
    else
        set relativenumber!
    endif
    set number?
endfunc
nnoremap <F2> :call HideNumber()<CR>

" F3 换行开关
nnoremap <F3> :set wrap! wrap?<CR>

" F6 显示不可见字符
nnoremap <F6> :set list! list?<CR>

" F7 粘贴模式
set pastetoggle=<F7>
au InsertLeave * set nopaste

" F8 语法高亮开关
nnoremap <F8> :exec exists('syntax_on') ? 'syn off' : 'syn on'<CR>

" F10 新建标签 / Space-F10 浏览当前目录
nnoremap <F10> :tabnew<CR>
nnoremap <Space><F10> :tabnew .<CR>

""""""""""""""""""""""""""""""""""""""""""""""""
"              < 文件类型设置 >                "
""""""""""""""""""""""""""""""""""""""""""""""""
autocmd BufRead *.plot set filetype=gnuplot
autocmd BufRead *.md set filetype=markdown
autocmd BufRead *.tex set filetype=tex

" Web / Flutter / 配置常用 2 空格
autocmd FileType dart,javascript,typescript,html,css,json,yaml
            \ setlocal tabstop=2 softtabstop=2 shiftwidth=2 expandtab

" Python / Lua / Shell / Vim 保持 4 空格
autocmd FileType python,lua,sh,vim
            \ setlocal tabstop=4 softtabstop=4 shiftwidth=4 expandtab

" Makefile 必须用制表符
autocmd FileType make setlocal noexpandtab

""""""""""""""""""""""""""""""""""""""""""""""""
"              < 其他设置 >                    "
""""""""""""""""""""""""""""""""""""""""""""""""
set completeopt=longest,menu
set wildignore=*.o,*~,*.pyc,*.class

" TODO / FIXME 等高亮
if has("autocmd")
    if v:version > 701
        autocmd Syntax * call matchadd('Todo', '\W\zs\(TODO\|FIXME\|CHANGED\|DONE\|XXX\|BUG\|HACK\|NOTE\|INFO\|IDEA\|NOTICE\)')
    endif
endif
