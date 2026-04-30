# ~/.bashrc
# ==========================================
# ⚡ Bash Line Editor (Syntax Highlighting) - MUST BE AT TOP
# ==========================================
[[ $- == *i* ]] && source ~/.local/share/blesh/ble.sh --noattach

# ==========================================
# 1. SAFETY CHECK (Non-interactive)
# ==========================================
case $- in
*i*) ;;
*) return ;;
esac

# ==========================================
# 2. CUSTOM PRO ALIASES (CTF / ICPC / DEV)
# ==========================================
# Neovim
alias v='nvim'
alias vi='nvim'
alias nvimconf='cd ~/.config/nvim && nvim'

# Competitive Programming (C++ 17)
# gpp compile + run
alias gpp='g++ -std=c++17 -O2 -Wall'
alias gpr='g++ -std=c++17 -O2 -Wall main.cpp -o main && ./main'

# Cybersecurity & Tools
alias myip='curl ifconfig.me; echo'
alias lsgit='git log --oneline --graph --decorate'
alias pwn='chmod +x'
alias discord="bash ~/.config/tmux/scripts/discord_bridge.sh"

# System
alias reload='source ~/.bashrc && echo "🚀 Bashrc Reloaded!"'
alias cls='clear'

# 🔥 NEW: The Holy Trinity (bat, eza)
# Bat (Better Cat)
alias cat='batcat --style=plain'
alias bat='batcat'

# Eza (Better LS with icons)
alias ls='eza --icons --group-directories-first'
alias ll='eza -alF --icons --group-directories-first --header'
alias la='eza -A --icons --group-directories-first'
alias tree='eza --tree --icons'

# ==========================================
# 3. DEFAULT UBUNTU SETTINGS (CLEANED)
# ==========================================
HISTCONTROL=ignoreboth
shopt -s histappend
HISTSIZE=1000
HISTFILESIZE=2000
shopt -s checkwinsize
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# Enable GRC for colored outputs
if [ -f /etc/profile.d/grc.bashrc ]; then
  source /etc/profile.d/grc.bashrc
fi

# Bash Completion
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

# ==========================================
# 4. PATH & TOOLS
# ==========================================
export PATH="$PATH:/opt/nvim-linux64/bin"

# Starship Prompt
eval "$(starship init bash)"

# Zoxide (Better CD) - Initialization
eval "$(zoxide init bash)"

# Clean start for tmux without crashing the server
if command -v tmux &>/dev/null && [ -z "$TMUX" ]; then
  tmux has-session -t default 2>/dev/null
  if [ $? -eq 0 ]; then
    tmux kill-session -t default
  fi
  tmux new-session -s default
fi

# ==========================================
# ⚡ Attach BLE.SH (Syntax Highlighting) - MUST BE AT BOTTOM
# ==========================================
[[ ${BLE_VERSION-} ]] && ble-attach
