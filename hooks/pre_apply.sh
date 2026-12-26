#!/usr/bin/env bash
# heimdal pre_apply hook: runs before `heimdal apply` installs packages and
# links dotfiles. heimdal.yaml calls this script; each step below used to be
# its own hook there.
#
# A failed step doesn't stop the ones after it. The script exits 1 when any
# step failed, which heimdal reports as "Hook failed (ignored)".
#
# No `set -e`/pipefail on purpose: steps handle their own failures, and
# `cmd | grep -q` would look like a failure under pipefail.
set -u

os="$(uname -s)" # Darwin or Linux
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

adopt_chrome() {
  brew list --cask google-chrome >/dev/null 2>&1 ||
    brew install --cask --adopt google-chrome
}

trust_moshi_tap() {
  brew tap rjyo/moshi && brew trust rjyo/moshi
}

if [[ "$os" == Darwin ]]; then
  step "Adopt a manually installed Chrome into Homebrew" adopt_chrome
  step "Moshi: tap and trust its Homebrew tap (moshi-hook, the companion daemon)" trust_moshi_tap
fi

if ((${#failed[@]})); then
  printf '!! pre_apply: %d step(s) failed:\n' "${#failed[@]}" >&2
  printf '   - %s\n' "${failed[@]}" >&2
  exit 1
fi
