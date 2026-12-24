# Nushell environment. Nushell loads its own defaults first, so this file only
# holds changes. On macOS ~/Library/Application Support/nushell is a symlink to
# ~/.config/nushell (made by a heimdal post_apply hook).

use std/util "path add"

path add /opt/homebrew/bin
path add ($env.HOME | path join ".local/bin")
path add ($env.HOME | path join ".cargo/bin")
path add ($env.HOME | path join ".blood/bin")

$env.EDITOR = "nvim"
$env.VISUAL = "nvim"

# Shell integrations. Each one is generated into the user autoload dir, which
# Nushell sources automatically after config.nu; tools that aren't installed
# are skipped (and a stale script removed), so nothing breaks on a fresh Mac.
let autoload = $nu.user-autoload-dirs | first
mkdir $autoload

def --env gen-init [name: string, cmd: closure] {
    let file = $autoload | path join $"($name).nu"
    if (which $name | is-not-empty) {
        do $cmd | save --force $file
    } else if ($file | path exists) {
        rm $file
    }
}

gen-init zoxide { zoxide init nushell }
gen-init starship { starship init nu }
gen-init atuin { atuin init nu }
gen-init carapace {
    $env.CARAPACE_BRIDGES = 'zsh,fish,bash,inshellisense'
    carapace _carapace nushell
}
