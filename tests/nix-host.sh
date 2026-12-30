#!/usr/bin/env bash
set -euo pipefail

script=$PWD/scripts/nix-host.sh
sandbox=$(mktemp -d)
trap 'rm -rf "$sandbox"' EXIT
export HOME=$sandbox LOG=$sandbox/commands
mkdir "$HOME/dotfiles"

# No command in this test may invoke a real rebuild or modify the Nix store.
uname() { echo "$OS"; }
scutil() { echo "$HOST"; }
hostname() { echo "$HOST"; }
sudo() { echo "sudo $*" >> "$LOG"; }
nvd() { echo "nvd $*" >> "$LOG"; }
nix() {
  echo "nix $*" >> "$LOG"
  if [[ $1 == build ]]; then echo /nix/store/test-system; fi
  if [[ $1 == run ]]; then return "${CHECK_STATUS:-0}"; fi
}
export -f uname scutil hostname sudo nvd nix
export OS=Darwin HOST=neon
run() { : > "$LOG"; bash "$script" "$@"; }
expect() { grep -Fxq -- "$1" "$LOG" || { echo "Expected: $1" >&2; exit 1; }; }

run --help | grep -F 'dots switch' >/dev/null
run check main
expect 'nix run --no-update-lock-file .#nix-check -- main'
run update nixpkgs
expect 'nix flake update nixpkgs'
run switch
expect "sudo darwin-rebuild switch --flake $HOME/dotfiles#neon"
run switch carbon
expect "sudo darwin-rebuild switch --flake $HOME/dotfiles#carbon"
run diff
expect 'nix build --no-link --print-out-paths .#darwinConfigurations.neon.system'
expect 'nvd diff /run/current-system /nix/store/test-system'
run rollback
expect 'sudo darwin-rebuild --rollback'
run update
expect 'nix flake update'
expect 'nix run --no-update-lock-file .#nix-check --'

OS=Linux HOST=argon
run build >/dev/null
expect 'nix build --no-link --print-out-paths --impure .#nixosConfigurations.argon.config.system.build.toplevel'
run switch
expect "sudo nixos-rebuild switch --flake $HOME/dotfiles#argon --impure"
run rollback
expect 'sudo nixos-rebuild switch --rollback'
if run switch neon 2>/dev/null; then exit 1; fi
[[ ! -s $LOG ]]
HOST=unknown
if run switch 2>/dev/null; then exit 1; fi
[[ ! -s $LOG ]]
export HOST=argon CHECK_STATUS=1
if run switch; then exit 1; fi
if grep -q '^sudo ' "$LOG"; then exit 1; fi
