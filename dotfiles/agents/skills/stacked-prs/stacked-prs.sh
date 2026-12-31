#!/usr/bin/env bash
# Read-only checks for a single reviewed change. Approval stays with the user.
set -euo pipefail
export GIT_OPTIONAL_LOCKS=0
fail() { echo "stacked-prs: $*" >&2; exit 1; }
usage='Usage: stacked-prs.sh check PARENT [PATCH_FILE] | recheck PARENT REVIEW_JSON PATCH_FILE | verify FINGERPRINT | verify-commit FINGERPRINT'
case ${1:-} in -h|--help) echo "$usage"; exit ;; esac
case ${1:-}:$# in
  check:2|check:3|recheck:4|verify:2|verify-commit:2) ;;
  *) fail "$usage" ;;
esac
root=$(git rev-parse --show-toplevel)
cd "$root"
branch=$(git symbolic-ref HEAD) || fail 'Check out a branch before review.'
branch=${branch#refs/heads/}
head=$(git rev-parse HEAD)

# A Git ref cannot contain ':'. Carry the base name alongside its bound digest.
base=${2%%:*}
case $1 in
  check|recheck)
    [[ $base == "$2" ]] || fail 'Invalid base ref.'
    parent=$head
    range=("$parent")
    ;;
  verify)
    git diff --quiet --ignore-submodules=none -- || fail 'Unstaged changes remain. Check the staged patch.'
    parent=$head
    range=(--cached "$parent")
    ;;
  verify-commit)
    parent=$(git rev-parse HEAD^)
    [[ $(git rev-list --parents -n 1 "$head") == "$head $parent" ]] || fail 'Expected a single-parent commit.'
    range=("$parent" "$head")
    ;;
  *) fail "$usage" ;;
esac

case $base in
  refs/heads/*|refs/remotes/*)
    [[ $base != "refs/heads/$branch" ]] || fail 'Use an independent base branch.'
    if git symbolic-ref -q "$base" >/dev/null; then fail 'Use a direct base branch, not a symbolic ref.'; fi
    expected_parent=$(git show-ref --hash --verify "$base")
    [[ $expected_parent == "$parent" ]] || fail 'The base does not match the expected parent. Check for upstream changes.'
    ;;
  *) [[ $base == "$parent" ]] || fail 'Use a full branch ref or the exact expected parent commit ID.' ;;
esac

if [[ $1 != verify-commit ]]; then
  untracked=$(git ls-files --others --exclude-standard)
  [[ -z $untracked ]] || fail 'Untracked files found. Use git add -N for new task files or isolate the work.'
  unmerged=$(git ls-files --unmerged)
  [[ -z $unmerged ]] || fail 'Resolve conflicts before review.'
fi

# Bind approval to this branch, parent and patch, including modes and binary contents.
diff=(git diff --src-prefix=a/ --dst-prefix=b/ --no-color --no-ext-diff --no-textconv --ignore-submodules=none)
patch() { "${diff[@]}" --binary --full-index "$@" --; }
identify() {
  printf '%s:' "$base"
  { printf '%s\0%s\0%s\0' "$base" "$branch" "$1"; cat; } | git hash-object --stdin
}

if [[ $1 == check && $# == 3 ]]; then
  # Store only in a new private file outside the checkout, never overwrite a review.
  (umask 077; set -C; patch "${range[@]}" > "$3")
  fingerprint=$(identify "$parent" < "$3")
else
  fingerprint=$(patch "${range[@]}" | identify "$parent")
fi
if [[ $1 == verify || $1 == verify-commit ]]; then
  [[ $fingerprint == "$2" ]] || fail 'Review mismatch. Stop and review the current patch again.'
  exit 0
fi

if [[ $1 == recheck ]]; then
  [[ $base == "$(jq -er .base <<< "$3")" && $base == refs/* ]] ||
    fail 'Recheck requires the original independent base branch ref.'
  old=$(jq -er .parent <<< "$3")
  approved=$(jq -er .fingerprint <<< "$3")
  [[ $old =~ ^[0-9a-f]{40,64}$ && $old != "$parent" ]] || fail 'Expected a distinct previous parent.'
  git merge-base --is-ancestor "$old" "$parent" || fail 'Parent did not fast-forward.'

  # Require clean patch replay and an independent conflict-free tree merge to
  # agree. This prevents a hunk from jumping to a similar block after a conflict.
  scratch=$(mktemp -d)
  trap 'rm -rf "$scratch"' EXIT
  cp "$4" "$scratch/approved.patch"
  [[ $(identify "$old" < "$scratch/approved.patch") == "$approved" ]] || fail 'Branch or saved patch changed.'
  expected=$(
    set -e
    objects=$(git rev-parse --path-format=absolute --git-path objects)
    export GIT_INDEX_FILE="$scratch/index"
    export GIT_ALTERNATE_OBJECT_DIRECTORIES="$objects${GIT_ALTERNATE_OBJECT_DIRECTORIES:+:$GIT_ALTERNATE_OBJECT_DIRECTORIES}"
    export GIT_OBJECT_DIRECTORY="$scratch/objects"
    mkdir "$GIT_OBJECT_DIRECTORY"
    git read-tree "$old"
    git apply --cached --whitespace=nowarn "$scratch/approved.patch"
    reviewed_tree=$(git write-tree)
    merged=$(git merge-tree --write-tree --merge-base="$old" "$parent" "$reviewed_tree") ||
      fail 'Cannot merge the reviewed tree cleanly. Request fresh approval.'
    git read-tree "$parent"
    git apply --cached --whitespace=nowarn "$scratch/approved.patch"
    [[ $(git write-tree) == "$merged" ]] || fail 'Replay and merge disagree. Request fresh approval.'
    patch --cached "$parent" | identify "$parent"
  )
  [[ $expected == "$fingerprint" ]] || fail 'Patch changed after the fast-forward. Request fresh approval.'
fi

"${diff[@]}" --check "$parent" --
# Without -z, Git quotes paths with tabs or newlines. Only read the first two fields.
counts=$("${diff[@]}" --numstat "$parent" -- | awk -F '\t' '
  $1 == "-" { binary++; next }
  { additions += $1; deletions += $2 }
  END { print NR, additions+0, deletions+0, binary+0 }')
read -r files additions deletions binary <<< "$counts"
(( files > 0 )) || fail 'No changes to review.'
jq -n --arg base "$2" --arg branch "$branch" --arg parent "$parent" --arg fingerprint "$fingerprint" \
  --argjson files "$files" --argjson additions "$additions" --argjson deletions "$deletions" \
  --argjson binary "$binary" '($additions + $deletions) as $total |
    {base: $base, branch: $branch, parent: $parent, fingerprint: $fingerprint, files: $files,
     additions: $additions, deletions: $deletions, binaryFiles: $binary,
     total: $total, withinBudget: ($total <= 300)}'
