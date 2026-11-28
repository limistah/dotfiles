source "$HOME/.config/zsh/init.zsh"

# Prioritize cargo bin over homebrew for latest heimdal
export PATH="$HOME/.cargo/bin:$PATH"

. "$HOME/.local/bin/env"

# Hermes Agent — ensure ~/.local/bin is on PATH
export PATH="$HOME/.local/bin:$PATH"

# Added by codebase-memory-mcp install
export PATH="/Users/aleemisiaka/.local/bin:$PATH"
