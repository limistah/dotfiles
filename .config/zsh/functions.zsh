function gacp() {
    git add .
    git commit -m "$1"
    git push
}

# start work here: open (or switch to) a Rex session named after the directory,
# with Editor (nvim), Opencode AI and CLI tabs. Usage: swh [dir]
function swh() {
    local dir="$(builtin cd "${1:-.}" && pwd -P)" || return
    local session="${dir##*/}"
    local cli_tab="CLI"
    [[ "$dir" == *"/Work/kredete"* ]] && cli_tab="Service CLI"

    if ! command -v rex >/dev/null 2>&1; then
        echo "swh: rex not found" >&2
        return 1
    fi

    local id
    id=$(rex ls --json | jq -r --arg l "$session" \
        'first(.sessions[] | select(.label == $l) | .session_id) // empty')

    if [[ -z "$id" ]]; then
        id=$(rex new "$session" -c "$dir" --window Editor --json -- nvim "$dir" |
            jq -er '.session_id') || return
        rex window new -s "$id" "Opencode AI" -c "$dir" --focus=false -- opencode >/dev/null
        rex window new -s "$id" "$cli_tab" -c "$dir" --focus=false >/dev/null
    fi

    rex do session.select session_id="$id" >/dev/null 2>&1 ||
        echo "swh: session '$session' is ready; pick it with cmd+k"
}
