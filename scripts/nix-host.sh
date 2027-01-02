#!/usr/bin/env bash
set -euo pipefail

fail() { echo "$*" >&2; exit 1; }
check() { nix run --no-update-lock-file .#nix-check -- "$@"; }

case ${1:-} in
  ''|help|-h|--help)
    cat <<'HELP'
Usage: dots <command> [arguments]

  dots check [base]       Lint and evaluate all hosts (default base: origin/main)
  dots doctor [host]      Check tools, the Nix store and configuration
  dots update [inputs...] Update flake inputs, then validate
  dots build [host]       Build without activating
  dots diff [host]        Compare the build with the active system
  dots switch [host]      Validate and activate the configuration
  dots rollback           Activate the previous generation

Hosts: carbon or neon on macOS, argon on Linux. Defaults to this machine.
HELP
    exit 0
    ;;
  check)
    [[ $# -le 2 ]] || fail 'Usage: dots check [base]'
    cd "$HOME/dotfiles"
    shift
    check "$@"
    exit
    ;;
esac

# Rollback must work even if the checkout or its flake is broken.
os=$(uname -s)
case $os in
  Darwin) rebuild=darwin-rebuild ;;
  Linux) rebuild=nixos-rebuild ;;
  *) fail "Unsupported system: $os" ;;
esac

case ${1:-} in
  rollback)
    [[ $# == 1 ]] || fail 'Rollback uses the current system profile.'
    if [[ $os == Darwin ]]; then
      sudo darwin-rebuild --rollback
    else
      sudo nixos-rebuild switch --rollback
    fi
    exit
    ;;
  update)
    cd "$HOME/dotfiles"
    shift
    nix flake update "$@"
    check
    exit
    ;;
  switch|build|diff|doctor) [[ $# -le 2 ]] || fail 'Specify at most one host.' ;;
  *) fail "Unknown command '$1'. Run dots --help." ;;
esac

cd "$HOME/dotfiles"
host=${2:-}
if [[ -z $host ]]; then
  if [[ $os == Darwin ]]; then
    host=$(scutil --get LocalHostName)
  else
    host=$(hostname -s)
  fi
fi

flags=(--no-update-lock-file)
case $os:$host in
  Darwin:carbon|Darwin:neon) target=".#darwinConfigurations.$host.system" ;;
  Linux:argon)
    target=".#nixosConfigurations.$host.config.system.build.toplevel"
    flags+=(--impure)
    ;;
  *) fail "Unknown host '$host' for $os. Specify a compatible host explicitly." ;;
esac

preflight() {
  local features
  command -v nix >/dev/null || fail 'Missing command: nix'
  features=$(nix config show experimental-features) ||
    fail 'Cannot read Nix configuration. Make sure that nix-command and flakes are enabled.'
  [[ " $features " == *' nix-command '* && " $features " == *' flakes '* ]] ||
    fail 'Enable nix-command and flakes in your Nix configuration.'
  nix store info || fail 'Cannot contact the Nix store.'
  if [[ $os == Darwin ]]; then
    local ghostty="$HOME/.config/ghostty"
    if [[ -L $ghostty || ( -e $ghostty && ! -d $ghostty ) ]]; then
      fail 'Ghostty: Move ~/.config/ghostty aside before activation. Keep any symlink target unchanged.'
    fi
    (unset DEVELOPER_DIR; xcrun --sdk macosx clang --version >/dev/null) ||
      fail 'Xcode tools are not ready. Resolve the Xcode error above before activation.'
  fi
}

build() { nix build --no-link --print-out-paths "${flags[@]}" "$target"; }
case $1 in
  build) build ;;
  diff)
    result=$(build)
    nvd diff /run/current-system "$result"
    ;;
  switch)
    preflight
    check
    sudo "$rebuild" switch --flake "$HOME/dotfiles#$host" "${flags[@]}"
    ;;
  doctor)
    echo "Host: $host ($os)"
    for tool in git nix nvd sudo "$rebuild"; do
      command -v "$tool" || fail "Missing command: $tool"
    done
    [[ -e /run/current-system ]] || fail 'Missing active system at /run/current-system.'
    preflight
    check
    ;;
esac
