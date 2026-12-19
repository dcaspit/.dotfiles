# ~/.zshrc: config for interactive shells. The source is ~/.dotfiles/home/.zshrc.
# Put secrets and values for one machine in ~/.zshrc.local. Git does not track that file.

# oh-my-zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(git)
[ -s "$ZSH/oh-my-zsh.sh" ] && source "$ZSH/oh-my-zsh.sh"

# zoxide
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"

# pipx
export PATH="$PATH:$HOME/Library/Python/3.9/bin"
export PATH="$PATH:$HOME/.local/bin"

# nvm
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# Values for this machine only: secrets, project variables, employer scripts.
# Keep this line here. A script in that file can write PATH again, and then it
# removes the PATH entries that come before it.
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"

# Java and Android
export JAVA_HOME=/Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home
export ANDROID_HOME="$HOME/Library/Android/sdk"
export PATH="$PATH:$ANDROID_HOME/emulator"
export PATH="$PATH:$ANDROID_HOME/platform-tools"

# opencode
export PATH="$HOME/.opencode/bin:$PATH"

# Completions that tools install (sentry)
fpath=("$HOME/.local/share/zsh/site-functions" $fpath)

# bun
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# The dotfiles CLI
[ -x "$HOME/.dotfiles/dot" ] && alias dot="$HOME/.dotfiles/dot"
