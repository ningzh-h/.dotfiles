""""""""""""""""""""""""""""""""""""""""""""""""
"              < Vim 设置 >                    "
"                                              "
""""""""""""""""""""""""""""""""""""""""""""""""
set nocompatible                  " 与 vi 不兼容，必须放在第一个
                                  " 否则会影响后面的设置


""""""""""""""""""""""""""""""""""""""""""""""""
"              < UI 设置 >                     "
"                                              "
""""""""""""""""""""""""""""""""""""""""""""""""
syntax on                         " 启用语法高亮
set shortmess+=I                  " 关闭 vim 的默认启动文字（援助索马里儿童）
set autoread                      " 启用自动载入
set number                        " 显示代码行数
set relativenumber                " 显示相对行号
set laststatus=2                  " 始终显示状态栏
set showcmd                       " 底部显示命令历史记录
set noshowmode                      " 显示当前 vim 模式
set showmatch                     " 高亮匹配的括号{[()]}
set matchtime=2                   " 闪烁次数
set cursorline                    " 突出当前行
set cursorcolumn                  " 突出当前列
set wildmenu                      " 似乎是命令行的补全？
set textwidth=80
" set background=dark
colorscheme desert
set t_Co=256

set guifont=Hack\ Nerd\ Font\ Mono\ 11
" GUI 下主题设置
" if has("gui_running")
"    set guifont=Monaco:h14
"    if has("gui_gtk2")
"        set guifont=Hack\ Nerd\ Font\ Mono:h11
"    elseif has("gui_macvim")
"        set guifont=Hack\ Nerd\ Font\ Mono\ 11
"    elseif has("gui_win32")
"        set guifont=Hack_Nerd_Font_Mono:h11
"    endif
"    set guioptions-=T
"    set guioptions+=e
"    set guioptions-=r
"    set guioptions-=L
"    set guitablabel=%M\ %t
"    set showtabline=1
"    set linespace=2
"    set noimd
"    set t_Co=256
" endif

filetype on                       " 检测文件类型
filetype plugin indent on         " 启用自动补全、插件、缩进、文件类型

" 插入模式下用绝对行号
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
"                                              "
""""""""""""""""""""""""""""""""""""""""""""""""
set backspace=indent,eol,start    " 插入模式下允许使用退格键
set nowrap                        " 取消自动换行
set title                         " 设置终端标题为当前文件名与路径
set hidden                        " 隐藏缓冲区，这样在未保存时也可以打开新的文件
set noerrorbells visualbell t_vb= " 禁用蜂鸣声，很吵
set mouse+=a                      " 启用鼠标
set mousemodel=popup              " 按下右键弹出菜单
set autowrite                     " 自动保存
set history=1000                  " 记住更多命令与搜索历史
set undolevels=1000               " 多级撤销

" 搜索设置
" 搜索大小写检查
set ignorecase                    " 搜索不区分大小写
set smartcase                     " 如果全是小写则不区分大小写，否则区分大小写
set showmatch                     " 设置显示匹配括号
set hlsearch                      " 高亮搜索词
set incsearch                     " 键入时显示搜索匹配项

" 缩进设置
set tabstop=4                     " 一个制表符即四个空格
set softtabstop=4                 " 一个退格键可以一次删掉四个空格
set shiftwidth=4                  " 自动缩进使用的空格数
set autoindent                    " 自动缩进
set copyindent                    " 自动缩进时复制前一个的缩进
set shiftround                    " 使用 < 和 > 缩进时使用 shiftwidth 的倍数
set smarttab                      " 根据 shiftwidth 而非 tabstop 在行首插入制表符
set expandtab                     " 把制表符展开为空格, Python 量身定制
set ai



""""""""""""""""""""""""""""""""""""""""""""""""
"              < 编码格式 >                    "
"                                              "
""""""""""""""""""""""""""""""""""""""""""""""""
set encoding=utf-8                " 新文件编码为 UTF-8
set fileencodings=utf-8,cp936,bg18030,big5,euc-jp,euc-kr,latin1
                                  " 自动判断编码时，依次尝试以下编码
set helplang=cn
set termencoding=utf-8            " 这个只影响普通模式的 vim


""""""""""""""""""""""""""""""""""""""""""""""""
"              < 键位映射 >                    "
"                                              "
""""""""""""""""""""""""""""""""""""""""""""""""
" 解绑 Q 键，防止进入 Ex 模式
nmap Q <Nop>

" 不使用上下左右而用 h/j/k/l，慢慢习惯 Vim 吧哈哈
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
" 会造成k空行上不去的问题，且已设置为不换行，故不再使用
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

" jk 替换 Esc （CapsLk）
inoremap jk <Esc>

" 加速滚动
nnoremap <C-e> 2<C-e>
nnoremap <C-y> 2<C-y>

" 去掉搜索高亮
noremap <leader>/ :nohls<CR>

" Ctrl-z 强制暂停太讨厌，改成全选（嘻嘻）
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

" F1 - F12 快捷键设置
" F1 切换相对行号与绝对行号
nnoremap <F1> :call NumberToggle()<CR>
" F2 行号开关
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
" F4 C，C++ 调试
func! Rungdb()
    exec "w"
    if (&filetype == 'c'|| &filetype == 'cpp')
        exec "!g++ % -g -o %<"
        exec "!gdb ./%<"
    elseif &filetype == 'python'
        exec "!python -m ipdb %"
        exec "!python -m ipdb %<"
    endif
endfunc
map <F4> :call Rungdb()<CR>
" F5 编译运行 C C++ Python Shell JavaScript Ruby
func! CompileRunGcc()
    exec "w"
    if &filetype == 'c'
        if exists("/usr/bin/color_compile")
            exec "!gcc % -o %< -lm -lpthread -Wall -std=gnu1x"
            exec "! ./%<"
        else
            exec "!color_compile gcc % -o %< -lm -lpthread -Wall -std=gnu1x"
            exec "! ./%<"
        endif
    elseif &filetype == 'cpp'
		if exists("/usr/bin/color_compile")
		    exec "! g++ % -o %< -lm -Wall"
			exec "! ./%<"
		else
			exec "!color_compile g++ % -o %< -lm -Wall"
			exec "! ./%<"
        endif
	elseif &filetype == 'py'
        exec "!python ./%"
        " exec "!/usr/bin/env python %"
    elseif &filetype == 'sh'
        :!sh ./%
    elseif &filetype == 'java'
        exec "!javac %"
        exec "!java %<"
    endif
endfunc
map <F5> :call CompileRunGcc()<CR>
" F6 显示可打印字符开关
nnoremap <F6> :set list! list?<CR>
" F7 粘贴模式，用于有格式的代码粘贴
set pastetoggle=<F7>               " 插入模式下，按 <F6> 进入粘贴模式
                                   " 可以粘贴大量代码不被自动换行
au InsertLeave * set nopaste       " 退出插入模式无法进入粘贴模式
" F8 彩色开关，关闭加快大文件展示
nnoremap <F8> :exec exists('syntax_on') ? 'syn off' : 'syn on'<CR>
" F9 打开 NERDTree
nnoremap <F9> :NERDTreeToggle<CR>
" F10 新建标签，Space-F10 列出当前目录文件
nnoremap <F10> :tabnew<CR>
nnoremap <Space><F10> :tabnew .<CR>
" F11 Ubuntu 终端全屏键


""""""""""""""""""""""""""""""""""""""""""""""""
"              < 文件设置 >                    "
"                                              "
""""""""""""""""""""""""""""""""""""""""""""""""
" Help filetype detection
autocmd BufRead *.plot set filetype=gnuplot
autocmd BufRead *.md set filetype=markdown
autocmd BufRead *.tex set filetype=tex

" Ruby Dart 文件缩进为 2
"autocmd FileType ruby set tabstop=2 shiftwidth=2 softtabstop=2 expandtab ai
"autocmd FileType dart set tabstop=2 shiftwidth=2 softtabstop=2 expandtab ai

" 保存 Python 文件时删除多余空格，因使用会出现开启文字，已弃用
"fun! <SID>StripTrailingWhitespace()
"    let l = line(".")
"    let c = col(".")
"    %s/\s+$//e
"    call cursor(l, c)
"endfun
"autocmd FileType c,cpp,java,go,php,js,dart,xml,yaml,perl,rust,html,css
"autocmd BufWritePre <buffer> :call <SID>StripTrailingWhitespace()

" 定义函数自动插入文件头
function! AutoSetFileHead()
    if &filetype == 'python'
        call setline(1, "\#!/usr/bin/env\ python")
        call setline(2, "\#\ -*-\ coding: utf-8\ -*-")
        call setline(3, "")
        call setline(4, "def\ main\(\):")
        call setline(5, "\ \ \ \ ")
        call setline(6, "\ \ \ \ return")
        call setline(7, "")
        call setline(8, "if __name__== \'__main__\':")
        call setline(9, "\ \ \ \ main\(\)")
        call cursor(5, 4)
    elseif &filetype == 'sh'
        call setline(1, "\#!/bin/bash")
    elseif &filetype == 'c'
        call setline(1, "\#include <stdio.h>")
        call setline(2, "")
        call setline(3, "int\ main\(int\ argc,\ char\ *argv[]\)\ \{")
        call setline(4, "\ \ \ \ ")
        call setline(5, "\ \ \ \ return\ 0;")
        call setline(6, "\}")
        call cursor(4, 4)
    elseif &filetype == 'cpp'
        call setline(1, "\#include <iostream>")
        call setline(2, "using namespace std;")
        call setline(3, "")
    endif
    " 新建文件后，自动定位到文件末尾
    normal G
    normal o
    normal o
endfunc
autocmd BufNewFile *.sh,*.py,*.c,*.cpp exec ":call AutoSetFileHead()"


""""""""""""""""""""""""""""""""""""""""""""""""
"              < 插件管理 >                    "
"                                              "
""""""""""""""""""""""""""""""""""""""""""""""""
call plug#begin('~/.vim/plugged')

Plug 'preservim/NERDTree'          " NERDTree: 文件树 1
Plug 'easymotion/vim-easymotion'   " vim-easymotion: 快速移动到字符
Plug 'roxma/vim-tmux-clipboard'    " vim-tmux-clipboard: 使不同 tmux 窗口中的 vim 共用一个剪切板 1
Plug 'tpope/vim-fugitive'          " vim-fugitive: git 插件 0
Plug 'airblade/vim-gitgutter'      " vim-gitgutter
Plug 'junegunn/gv.vim'             " gv.vim: git 提交浏览器 0
Plug 'xuyuanp/nerdtree-git-plugin' " nerdtree-git-plugin: 在 NERDTree 中显示文件 git 状态
Plug 'itchyny/lightline.vim'       " lightline.vim: 好看的状态栏 0
Plug 'junegunn/goyo.vim'
Plug 'junegunn/limelight.vim'      " limelight.vim: 聚焦本段
Plug 'rhysd/vim-grammarous'        " vim-grammarous: 又是语法检查嘿嘿
Plug 'joom/vim-commentary'         " vim-commentary: 注释
Plug 'andymass/vim-matchup'        " vim-matchup: 自动配对 if-fi
Plug 'romainl/vim-cool'            " vim-cool: 搜索完自动关掉高亮

" 语言支持
Plug 'w0rp/ale'                    " ale: 语法检查
Plug 'maximbaz/lightline-ale'      "这个好像也是语法检查，在状态栏上加图标
Plug 'mechatroner/rainbow_csv'        " rainbow_csv: csv 颜色展示
Plug 'plasticboy/vim-markdown'     " vim-markdown: md 支持 1
Plug 'mzlogin/vim-markdown-toc'    " vim-matkdown-toc: md 中的 toc 支持
Plug 'iamcco/markdown-preview.nvim', { 'do': { -> mkdp#util#install() }, 'for': ['markdown', 'vim-plug']}
                                   " markdown-preview.nvim: md 目录生成器
Plug 'lervag/vimtex'               " vimtex: latex 支持
Plug 'ap/vim-css-color'            " vim-css-color: css 支持
Plug 'elzr/vim-json'               " vim-json: json 支持
Plug 'rust-lang/rust.vim'          " rust.vim: rust 支持
Plug 'vim-python/python-syntax'    " python-syntax: python 支持
Plug 'fatih/vim-go', {'do': ':GoUpdateBinaries'}
                                   " vim-go: go 支持
Plug 'stephpy/vim-yaml'            " vim-yaml: yaml 支持
Plug 'vim-pandoc/vim-pandoc'
Plug 'vim-pandoc/vim-pandoc-syntax'
                                   " vim-pandoc & vim-pandoc-syntax: pandoc 支持
Plug 'chrisbra/colorizer'          " colorizer: 颜色十六进制与颜色名称着色器
Plug 'frazrepo/vim-rainbow'        " vim-rainbow: 彩色代码显示
Plug 'neoclide/coc.nvim', {'branch': 'release'}
                                   " 自动补全

" 字体修补
Plug 'ryanoasis/vim-devicons'      " vim-devicons: 添加图标
call plug#end()

" coc.nvim 自动补全设置
if isdirectory($HOME . "/.vim/plugged/coc.nvim")
    call coc#add_extension(
       \'coc-git',
       \'coc-go',
       \'coc-highlight',
       \'coc-eslint',
       \'coc-xml',
       \'coc-css',
     \)
endif

" NEDTree 键位设置
nnoremap <leader>n :NERDTreeToggle<CR>
nnoremap <leader>f :NERDTreeFind<CR>

" vim-tmux-clipboard 选项
let g:vim_tmux_clipboard#loadb_option = '-w'

" vim-markdown 选项
let g:vim_markdown_folding_disabled = 1
                                   " 禁用折叠
let g:vim_markdown_no_default_key_mappings = 1
                                   " 禁用默认键映射
let g:vim_markdown_math = 1        " 启用数学公式
let g:vim_markdown_strikethrough = 1
                                   " 启用删除线
let g:vim_markdown_borderless_table = 1
                                   " 表格有边框
map asdf <Plug>Markdown_MoveToParentHeader
                                   " 键位映射
" ale 配置
let g:ale_enabled = 1
" For quick startup
let g:ale_lint_on_enter = 0
let g:ale_lint_on_save = 1
" Set this variable to 1 to fix files when you save them.
let g:ale_fix_on_save = 1
let g:ale_float_preview=1
let g:ale_fixers = {
    \ '*': ['remove_trailing_lines', 'trim_whitespace'],
    \ 'javascript': ['prettier'],
    \ 'css': ['prettier'],
    \ 'html': ['prettier'],
    \ 'markdown': ['prettier'],
    \ 'json': ['prettier'],
    \ 'yaml': ['prettier'],
    \ }
nmap <silent> [a <Plug>(ale_previous_wrap)
nmap <silent> ]a <Plug>(ale_next_wrap)

" vimtex
let g:tex_flavor="latex"

" Limelight
nmap <Leader>l :Limelight<CR>
nmap <leader>L :Limelight!<CR>
xmap <Leader>l :Limelight<CR>
xmap <leader>L :Limelight!<CRCR>

" vim-commentary 键位设置
nmap <Space>, gcc<CR>

" coc.nvim
" Use <Tab> and <S-Tab> to navigate the completion list
inoremap <expr> <Tab> pumvisible() ? "\<C-n>" : "\<Tab>"
inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"


""""""""""""""""""""""""""""""""""""""""""""""""
"              < 其他设置 >                    "
"                                              "
""""""""""""""""""""""""""""""""""""""""""""""""
" 自动补全配置
set completeopt=longest,menu       " 让 vim 的补全菜单与一般 IDE 一致
"set wildmenu                       " 增强模式中的命令行自动完成操作
set wildignore=*.o,*~,*.pyc,*.class" 忽略编译文件

" TODO NOTE FIXME 高亮
if has("autocmd")
    if v:version > 701
        autocmd Syntax * call matchadd('Todo', '\W\zs\(TODO\|FIXME\|CHANGED\|DONE\|XXX\|BUG\|HACK\|NOTE\|INFO\|IDEA\|NOTICE\)')
    endif
endif
