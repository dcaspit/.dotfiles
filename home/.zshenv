# ~/.zshenv: config for all zsh shells. The source is ~/.dotfiles/home/.zshenv.

# Rust
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

export PRE_COMMIT_CONCURRENCY=4
