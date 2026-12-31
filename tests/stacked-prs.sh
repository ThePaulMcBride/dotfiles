#!/usr/bin/env bash
set -euo pipefail

helper=$PWD/dotfiles/agents/skills/stacked-prs/stacked-prs.sh
repo=$(mktemp -d)
trap 'rm -rf "$repo"' EXIT
cd "$repo"
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
git init -q -b main
git config user.email test@example.org
git config user.name test
git config core.hooksPath /dev/null
git config commit.gpgSign false
git config diff.mnemonicPrefix true
echo old > file
git add file
git commit -qm base
git switch -qc feature
reject() {
  if "$helper" "$@" >/dev/null 2>&1; then
    echo "Unexpected success: $*" >&2
    exit 1
  fi
}
reject check refs/heads/main
echo new > file
printf '\000binary' > 'new file'
reject check refs/heads/main
git add -N 'new file'
summary=$("$helper" check refs/heads/main)
jq -e '.branch == "feature" and .additions == 1 and .deletions == 1 and .binaryFiles == 1 and .withinBudget' <<< "$summary" >/dev/null
id=$(jq -er .fingerprint <<< "$summary")
reject verify "$id"
git tag feature
git add file 'new file'
"$helper" verify "$id"
echo extra >> file
reject verify "$id"
git add file
reject verify "$id"
echo new > file
git add file
git commit -qm feature
"$helper" verify-commit "$id"
git switch -qc next
for ((i=0; i<301; i++)); do echo line; done > large
git add large
git tag main
reject check main
reject check refs/heads/main
"$helper" check refs/heads/feature | jq -e '.total == 301 and (.withinBudget | not)' >/dev/null
reject verify-commit "$id"

# Reapply the same edit after upstream inserted lines elsewhere in the file.
git commit -qm baseline
base=refs/remotes/origin/main
git update-ref "$base" HEAD
echo approved >> large
snapshot=$(mktemp -d "$repo/.git/review.XXXXXX")
git symbolic-ref refs/heads/alias refs/heads/next
reject check refs/heads/alias
review=$("$helper" check "$base" "$snapshot/patch")
old_id=$(jq -er .fingerprint <<< "$review")
reject recheck "$base" "$review" "$snapshot/patch"
git restore large
{ echo upstream; git show HEAD:large; } > large
git commit -qam upstream
echo approved >> large
git add large
reject verify "$old_id"
reject recheck "$(git rev-parse HEAD)" "$review" "$snapshot/patch"
reject recheck "$base" "$review" "$snapshot/patch"
git update-ref "$base" HEAD
git update-ref refs/heads/other HEAD
altered=$(jq '.base = "refs/heads/other"' <<< "$review")
reject recheck refs/heads/other "$altered" "$snapshot/patch"
updated=$("$helper" recheck "$base" "$review" "$snapshot/patch")
new_id=$(jq -er .fingerprint <<< "$updated")
"$helper" verify "$new_id"
echo changed >> large
reject recheck "$base" "$review" "$snapshot/patch"
git restore large
git switch -qc different
reject recheck "$base" "$review" "$snapshot/patch"
git switch -q next
cp "$snapshot/patch" "$snapshot/copy"
echo tampered >> "$snapshot/copy"
reject recheck "$base" "$review" "$snapshot/copy"
git commit -qm approved
"$helper" verify-commit "$new_id"
git update-ref "$base" HEAD
reject verify-commit "$new_id"

# A conflict cannot be carried forward as approval, even after a manual resolution.
echo proposed > file
review=$("$helper" check "$base" "$snapshot/conflict")
echo upstream > file
git commit -qam conflicting-change
echo proposed > file
git update-ref "$base" HEAD
reject recheck "$base" "$review" "$snapshot/conflict"

# Matching context elsewhere must not silently relocate a conflicting edit.
block() { printf 'a\nb\nc\n%s\nd\ne\nf\n' "$1"; }
blocks() { block "$1"; echo separator; block "$2"; }
blocks old old > file
git commit -qam duplicate
git update-ref "$base" HEAD
blocks proposed old > file
review=$("$helper" check "$base" "$snapshot/duplicate")
blocks upstream old > file
git commit -qam overlap
git update-ref "$base" HEAD
blocks upstream proposed > file
reject recheck "$base" "$review" "$snapshot/duplicate"
