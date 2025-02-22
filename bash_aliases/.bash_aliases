# 自定义 bash 设置

# 快速cd
alias dot="cd ~/.dotfiles"
alias ~~="cd ~"

# mv 时若文件名已存在，提示询问是否覆盖文件
alias mv="mv -i"


# git 相关简写
alias gs="git status"
alias gl="git log --all --graph --decorate"
alias gl1="git log --all --graph --decorate --oneline"
alias gd="git diff"
alias gp="git push"
alias gpl="git pull"
alias gaa="git add --all"
alias gcm="git commit -m"
alias gca="git commit -a"
alias gc="git clone"


# 防止打错
alias tumx="tmux"

# 下载包方便一点
alias sps="sudo pacman -S"

# vi 与 vim 与 neovim
alias vi="vim"
alias nv="nvim"