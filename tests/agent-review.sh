#!/usr/bin/env bash
set -euo pipefail

script=$PWD/dotfiles/agents/skills/tuicr/agent-review.sh
sandbox=$(mktemp -d)
trap 'rm -rf "$sandbox"' EXIT
export ZELLIJ=test LOG=$sandbox/log
mkdir "$sandbox/repo"
cd -P "$sandbox/repo"
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
git init -q -b main
# Create a disposable parent without using the user's hooks or signing settings.
git -c user.email=test@example.org -c user.name=test -c core.hooksPath=/dev/null \
  commit --allow-empty --no-gpg-sign -qm base
echo sample > sample
git add -N sample
REV=$(git rev-parse --short=7 HEAD)
export REV
zellij() {
  case $2 in
    new-tab) echo opened >> "$LOG"; echo 3 ;;
    list-panes) if [[ -e $LOG ]]; then echo "$PANES"; else echo '[]'; fi ;;
    dump-screen) printf '┌ Files · 0/%s ──┐\n+ Files · 0/1\n' "${COUNT:-1}" ;;
    close-pane) echo "$*" >> "$LOG" ;;
  esac
}
tuicr() {
  if [[ $2 == comments ]]; then echo '[]'; return; fi
  printf '[{"kind":"local","active":true,"slug":"test@main/staged-and-unstaged/%s","file_count":9,"anchor":"main"}]\n' "$REV"
}
export -f zellij tuicr
export PANES='[{"tab_id":3,"id":7,"tab_name":"review-repo","pane_command":"tuicr -w","pane_cwd":"'"$PWD"'"}]'
# A concurrent launch must not replace the tab ID returned by the wrapper.
concurrent=$(jq -c '. + [.[0] + {tab_id: 4, id: 8}]' <<< "$PANES")
PANES=$concurrent bash "$script" open | jq -e '.tab == 3 and .pane == 7' >/dev/null
if bash "$script" open 2>/dev/null; then exit 1; fi
bash "$script" status | jq -e '.files == 1 and .tab == 3' >/dev/null
bash "$script" comments | jq -e '. == []' >/dev/null
if COUNT=2 bash "$script" status 2>/dev/null; then exit 1; fi
if bash "$script" close 9 7 2>/dev/null; then exit 1; fi
if bash "$script" close 3 8 2>/dev/null; then exit 1; fi
bash "$script" close 3 7
grep -qx 'action close-pane --pane-id terminal_7' "$LOG"
export PANES='[{"tab_id":3,"id":7,"tab_name":"review-repo","pane_command":"zsh"}]'
if bash "$script" close 3 7 2>/dev/null; then exit 1; fi
[[ $(wc -l < "$LOG") -eq 2 ]]
