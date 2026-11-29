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


# ===== 镜像与代理（2026-11-29 DSH 配置）=====
# HuggingFace 走 hf-mirror（大文件会 308 跳 huggingface.co，需要代理）
export HF_ENDPOINT="${HF_ENDPOINT:-https://hf-mirror.com}"
export HF_HUB_DISABLE_TELEMETRY=1
proxy_on() {
  export http_proxy="http://127.0.0.1:20890" https_proxy="http://127.0.0.1:20890" \
         HTTP_PROXY="http://127.0.0.1:20890" HTTPS_PROXY="http://127.0.0.1:20890" \
         all_proxy="socks5://127.0.0.1:7894" ALL_PROXY="socks5://127.0.0.1:7894"
  export no_proxy="127.0.0.1,localhost,mirrors.aliyun.com,pypi.tuna.tsinghua.edu.cn,.aliyun.com,.tsinghua.edu.cn"
  echo "[proxy] 已开启（20890 HTTP / 7894 SOCKS5），镜像站直连"
}
proxy_off() {
  unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY no_proxy
  echo "[proxy] 已关闭"
}
