#!/usr/bin/env bash
# Manage a Git working-tree review. Other scopes use tuicr-wrapper-zellij.sh directly.
set -euo pipefail

fail() { echo "agent-review: $*" >&2; exit 1; }
usage='Usage: agent-review.sh {open|status|comments|close TAB_ID PANE_ID} [repository]'
case ${1:-} in
  open|status|comments) action=$1; shift ;;
  close) action=close; tab=${2:?Expected tab ID}; pane_id=${3:?Expected pane ID}; shift 3 ;;
  -h|--help) echo "$usage"; exit ;;
  *) fail "$usage" ;;
esac
[[ $# -le 1 ]] || fail "$usage"
wrapper=$(dirname "$0")/tuicr-wrapper-zellij.sh
root=$(git -C "${1:-.}" rev-parse --show-toplevel)
branch=$(git -C "$root" branch --show-current)
[[ -n $branch ]] || fail 'Use manual review for a detached HEAD.'
rev=$(git -C "$root" rev-parse --short=7 HEAD)

session() {
  tuicr review list --repo "$root" | jq -ce --arg branch "$branch" --arg rev "$rev" '
    map(select(.kind == "local" and .anchor == $branch and
      (.slug | endswith("/staged-and-unstaged/" + $rev)))) |
    if length == 1 then .[0] else empty end'
}

if [[ $action == comments ]]; then
  review=$(session) || fail 'No unique working-tree session for this branch and HEAD.'
  tuicr review comments --repo "$root" --session "$(jq -r .slug <<< "$review")"
  exit
fi

[[ -n ${ZELLIJ:-} ]] || fail 'Outside Zellij. Run tuicr -w manually.'
name=$(basename "$root")
name="review-${name//[^[:alnum:]_-]/-}"
panes() {
  zellij action list-panes -tcs --json | jq -ce --arg root "$root" --arg name "$name" '
    map(select(.tab_name == $name and .pane_cwd == $root and .pane_command == "tuicr -w"
      and (.is_plugin | not) and (.exited | not)))'
}

if [[ $action == close ]]; then
  id=$(panes | jq -er --arg tab "$tab" --arg pane "$pane_id" '
    map(select((.tab_id | tostring) == $tab and (.id | tostring) == $pane)) |
    if length == 1 then .[0].id else empty end') ||
    fail 'No unique review pane in that tab for this checkout.'
  zellij action close-pane --pane-id "terminal_$id"
  exit
fi

files=$(git -C "$root" diff --name-only -z HEAD | tr -cd '\000' | wc -c)
(( files > 0 )) || fail 'No tracked changes. Include new files with git add -N.'

# Persisted file_count can describe an earlier patch at the same HEAD.
status() {
  local pane review id screen
  pane=$(panes | jq -ce --arg tab "${launched:-}" '
    map(select($tab == "" or (.tab_id | tostring) == $tab)) |
    if length == 1 then .[0] else empty end') || return 1
  review=$(session) || return 1
  jq -e '.active' <<< "$review" >/dev/null || return 1
  id=$(jq -r .id <<< "$pane") || return 1
  screen=$(zellij action dump-screen --pane-id "terminal_$id") || return 1
  grep -Eq "^┌ Files · [0-9]+/$((files))([^0-9]|$)" <<< "$screen" || return 1
  jq -n --argjson pane "$pane" --argjson review "$review" --argjson files "$((files))" \
    '{tab: $pane.tab_id, pane: $pane.id, slug: $review.slug, files: $files}'
}

if [[ $action == open ]]; then
  existing=$(panes)
  [[ $existing == '[]' ]] || fail 'Review already open. Check status or close it before reopening.'
  launched=$(TUICR_TAB_ID_ONLY=1 "$wrapper" "$root" -- -w)
  [[ $launched =~ ^[0-9]+$ ]] || fail 'Missing Zellij tab ID.'
  for ((i=0; i<20; i++)); do
    if status; then exit 0; fi
    sleep 0.25
  done
else
  if status; then exit 0; fi
fi
fail 'Could not verify the live pane, working-tree session and file count. Inspect Zellij before proceeding.'
