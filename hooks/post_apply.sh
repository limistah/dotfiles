#!/usr/bin/env bash
# heimdal post_apply hook: runs after `heimdal apply` has installed packages
# and linked dotfiles. heimdal.yaml calls this script; each step below used to
# be its own hook there.
#
# A failed step doesn't stop the ones after it. The script exits 1 when any
# step failed, which heimdal reports as "Hook failed (ignored)".
#
# No `set -e`/pipefail on purpose: steps handle their own failures, and
# `cmd | grep -q` would look like a failure under pipefail.
set -u

os="$(uname -s)" # Darwin or Linux
dotfiles="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
failed=()

# step DESCRIPTION FUNCTION: print the description, run the function, and
# record it if it fails.
step() {
  local description="$1"
  shift
  echo "==> $description"
  if ! "$@"; then
    echo "!! Failed: $description" >&2
    failed+=("$description")
  fi
}

# Once ~/.gitconfig has the homepath filter, re-check out settings.json so
# @HOME@ becomes this machine's home (only while it still holds the
# placeholder).
claude_settings_home() {
  local f=.claude/settings.json
  git -C "$dotfiles" config filter.homepath.clean >/dev/null || return 0
  grep -q "@HOME@" "$dotfiles/$f" 2>/dev/null || return 0
  rm "$dotfiles/$f" && git -C "$dotfiles" checkout -- "$f"
}

# Also creates ~/.local/bin/env, which .zshrc sources.
install_uv() {
  [[ -x "$HOME/.local/bin/uv" && -f "$HOME/.local/bin/env" ]] && return 0
  curl -LsSf https://astral.sh/uv/install.sh | sh
}

# Official installer; it verifies the release's SHA-256. Later updates:
# blood update
install_blood() {
  [[ -x "$HOME/.blood/bin/blood" ]] && return 0
  local t rc
  t="$(mktemp -d)" || return
  curl -fsSL -o "$t/install.sh" \
    https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh &&
    sh "$t/install.sh"
  rc=$?
  rm -rf "$t"
  return "$rc"
}

# On macOS Nushell reads ~/Library/Application Support/nushell.
link_nushell_config() {
  local l="$HOME/Library/Application Support/nushell"
  [[ -e "$l" || -L "$l" ]] && return 0
  ln -s "$HOME/.config/nushell" "$l"
}

# Plugins at their lazy-lock.json versions, then Mason LSPs and formatters.
install_nvim_plugins() {
  command -v nvim >/dev/null 2>&1 || return 0
  nvim --headless "+Lazy! restore" +qa &&
    nvim --headless "+Lazy! load mason-tool-installer.nvim" \
      "+MasonToolsInstallSync" +qa
}

# Apple Silicon only. Installs only when Apple accepts the app and it is
# signed by Moshi Tech Limited (FL442366Y7).
install_moshi_app() {
  [[ -d /Applications/Moshi.app ]] && return 0
  [[ "$(uname -m)" == arm64 ]] || return 0
  local t rc
  t="$(mktemp -d)" || return
  curl -fsSL -o "$t/m.dmg" https://cdn.getmoshi.app/desktop-go/moshi-go-arm64.dmg &&
    spctl -a -t open --context context:primary-signature "$t/m.dmg" &&
    hdiutil attach -readonly -nobrowse -mountpoint "$t/mnt" "$t/m.dmg" >/dev/null &&
    spctl -a -t exec "$t/mnt/Moshi.app" &&
    codesign -dv "$t/mnt/Moshi.app" 2>&1 | grep -q "TeamIdentifier=FL442366Y7" &&
    ditto "$t/mnt/Moshi.app" /Applications/Moshi.app
  rc=$?
  hdiutil detach "$t/mnt" >/dev/null 2>&1
  rm -rf "$t"
  return "$rc"
}

# The daemon behind the agent inbox, approvals, Chat View and browser
# preview gateway.
start_moshi_hook() {
  brew services list | grep -q '^moshi-hook .*started' ||
    brew services start rjyo/moshi/moshi-hook
}

# Names and values only, nothing secret.
apply_moshi_settings() {
  local f="$HOME/.config/moshi/moshi-hook.settings" k v
  [[ -f "$f" ]] && command -v moshi-hook >/dev/null || return 0
  grep -v '^#' "$f" | while read -r k v; do
    [[ -n "$k" ]] && moshi-hook set "$k" "$v" >/dev/null
  done
  return 0
}

# Pairing with the phone is a manual step; until then, say how.
install_moshi_agent_hooks() {
  if moshi-hook status 2>/dev/null | grep -q '^status: *paired'; then
    moshi-hook install
    moshi-hook e2ee status 2>/dev/null | grep -q 'e2ee: on' ||
      moshi-hook e2ee enable
  else
    echo "Moshi: pair this host from the phone: run moshi-hook host setup (QR)" \
      "and scan it in Moshi, then heimdal apply again"
  fi
}

# The phone reaches this Mac over SSH (Remote Login) through Tailscale.
check_remote_login() {
  nc -z -G 2 127.0.0.1 22 >/dev/null 2>&1 ||
    echo "Moshi: turn on System Settings → General → Sharing → Remote Login" \
      "(your user only), and sign in to the Tailscale app"
}

step "Claude settings: replace the @HOME@ placeholder in settings.json" claude_settings_home
step "Install uv" install_uv
if [[ "$os" == Darwin || "$os" == Linux ]]; then
  step "Blood: install the toolchain to ~/.blood" install_blood
fi
if [[ "$os" == Darwin ]]; then
  step "Nushell: point ~/Library/Application Support/nushell at ~/.config/nushell" link_nushell_config
fi
step "Neovim: install plugins and Mason tools" install_nvim_plugins
if [[ "$os" == Darwin ]]; then
  step "Moshi Desktop: install the notarized app" install_moshi_app
  step "Moshi: run the moshi-hook daemon" start_moshi_hook
  step "Moshi: apply .config/moshi/moshi-hook.settings" apply_moshi_settings
  step "Moshi: install the agent hooks and turn on end-to-end encryption" install_moshi_agent_hooks
  step "Moshi: check that Remote Login is on" check_remote_login
fi

if ((${#failed[@]})); then
  printf '!! post_apply: %d step(s) failed:\n' "${#failed[@]}" >&2
  printf '   - %s\n' "${failed[@]}" >&2
  exit 1
fi
