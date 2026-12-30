#!/usr/bin/env bash
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"

# Enforce formatting as files change, without reformatting unrelated packages.
base=${1:-origin/main}
if [[ -z ${1:-} ]] && ! git show-ref --verify --quiet refs/remotes/origin/main; then
  base=main
fi
if [[ $base == 0000000000000000000000000000000000000000 ]]; then
  base=HEAD
fi
base=$(git merge-base "$base" HEAD)
git diff --name-only --diff-filter=ACMRT -z "$base" -- '*.nix' |
  while IFS= read -r -d '' file; do
    nixfmt --check "./$file"
  done

statix check .
deadnix --fail . --exclude hosts/argon/hardware-configuration.nix
git ls-files -z -- '*.sh' |
  while IFS= read -r -d '' file; do
    if [[ -f $file ]]; then
      shellcheck -- "$file"
    fi
  done
bash tests/agent-review.sh
bash tests/nix-host.sh
bash tests/stacked-prs.sh
nix flake check --all-systems --no-build --no-update-lock-file
