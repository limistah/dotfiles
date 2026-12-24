source "$HOME/.config/zsh/init.zsh"

# Prioritize cargo bin over homebrew for latest heimdal
export PATH="$HOME/.cargo/bin:$PATH"

# Puts ~/.local/bin (uv, uv tools, hf, ...) on PATH once; created by the uv installer hook
. "$HOME/.local/bin/env"

# Blood toolchain (installed to ~/.blood by the heimdal post_apply hook)
export PATH="$HOME/.blood/bin:$PATH"
