# cd
alias ~~="cd ~"
alias dot="cd ~/.dotfiles"

# mv
alias mv="mv -i"


# git
alias gs="git status"
alias gl="git log --all --graph --decorate"
alias gl1="git log --all --graph --decorate --oneline"
alias gd="git diff"
alias gp="git push"
alias gpl="git pull"
alias gad="git add --all"
alias gcm="git commit -m"
alias gca="git commit -a"
alias gc="git clone"


# tmux
alias tumx="tmux"
alias ta="tmux new -A -s"
alias tl="tmux ls"

# apt
alias sai="sudo apt install"

# vi & vim & neovim
alias vi="vim"
alias nv="nvim"


# === 本机专用别名（不提交）===
_dotfiles_alias_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -f "$_dotfiles_alias_dir/.bash_aliases.local" ]]; then
  . "$_dotfiles_alias_dir/.bash_aliases.local"
fi
unset _dotfiles_alias_dir

