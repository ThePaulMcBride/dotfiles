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
xcrun() {
  echo "xcrun $*" >> "$LOG"
  [[ ! ${DEVELOPER_DIR+x} ]] || return 1
  return "${XCODE_STATUS:-0}"
}
sudo() { echo "sudo $*" >> "$LOG"; }
nvd() { echo "nvd $*" >> "$LOG"; }
nix() {
  echo "nix $*" >> "$LOG"
  if [[ $* == 'config show experimental-features' ]]; then
    echo "${FEATURES-nix-command flakes}"
    return "${FEATURE_STATUS:-0}"
  fi
  if [[ $1 == store ]]; then return "${STORE_STATUS:-0}"; fi
  if [[ $1 == build ]]; then echo /nix/store/test-system; fi
  if [[ $1 == run ]]; then return "${CHECK_STATUS:-0}"; fi
}
export -f uname scutil hostname xcrun sudo nvd nix
export OS=Darwin HOST=neon
run() { : > "$LOG"; bash "$script" "$@"; }
expect() { grep -Fxq -- "$1" "$LOG" || { echo "Expected: $1" >&2; exit 1; }; }

run --help | grep -F 'dots switch' >/dev/null
run check main
expect 'nix run --no-update-lock-file .#nix-check -- main'
run update nixpkgs
expect 'nix flake update nixpkgs'
run switch
expect "sudo darwin-rebuild switch --flake $HOME/dotfiles#neon --no-update-lock-file"
expect 'nix config show experimental-features'
expect 'nix store info'
expect 'xcrun --sdk macosx clang --version'
DEVELOPER_DIR=/wrong/xcode run switch carbon
expect "sudo darwin-rebuild switch --flake $HOME/dotfiles#carbon --no-update-lock-file"

blocked() {
  local message=$1 output
  shift
  if output=$(run "$@" 2>&1); then
    echo "Expected failure: $*" >&2
    exit 1
  fi
  grep -Fq -- "$message" <<< "$output" || { echo "$output" >&2; exit 1; }
  if grep -Eq '^(sudo |nix run )' "$LOG"; then exit 1; fi
}
FEATURE_STATUS=1 blocked 'nix-command' switch
FEATURES='nix-command fetch-tree' blocked 'flakes' switch
STORE_STATUS=1 blocked 'Nix store' switch
XCODE_STATUS=1 blocked 'Xcode tools' switch
mkdir "$HOME/.config"
ln -s "$HOME/dotfiles" "$HOME/.config/ghostty"
blocked 'Ghostty' switch
rm "$HOME/.config/ghostty"
touch "$HOME/.config/ghostty"
blocked 'Ghostty' switch
rm "$HOME/.config/ghostty"
run diff
expect 'nix build --no-link --print-out-paths --no-update-lock-file .#darwinConfigurations.neon.system'
expect 'nvd diff /run/current-system /nix/store/test-system'
run rollback
expect 'sudo darwin-rebuild --rollback'
run update
expect 'nix flake update'
expect 'nix run --no-update-lock-file .#nix-check --'

OS=Linux HOST=argon
run build >/dev/null
expect 'nix build --no-link --print-out-paths --no-update-lock-file --impure .#nixosConfigurations.argon.config.system.build.toplevel'
ln -s "$HOME/dotfiles" "$HOME/.config/ghostty"
XCODE_STATUS=1 run switch
expect "sudo nixos-rebuild switch --flake $HOME/dotfiles#argon --no-update-lock-file --impure"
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
