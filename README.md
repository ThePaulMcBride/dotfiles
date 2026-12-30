# Dotfiles

Nix flake-based system configuration managing three machines:

| Host | Type | Description |
|------|------|-------------|
| **carbon** | macOS (aarch64-darwin) | Personal Mac |
| **neon** | macOS (aarch64-darwin) | Work Mac |
| **argon** | NixOS (x86_64-linux) | Desktop |

## Prerequisites

### macOS

1. Install Xcode from the Mac App Store
2. Install Xcode Command Line Tools:

   ```sh
   xcode-select --install
   ```

3. Install [Nix](https://determinate.systems/nix-installer/) using the Determinate installer

Homebrew, 1Password, and all other dependencies are installed automatically during the first build.

### NixOS

1. Boot the NixOS installer and complete the base installation
2. Nix is already available as part of the OS

## Fresh macOS Setup

1. Clone this repo via HTTPS (SSH isn't available yet on a fresh machine):

   ```sh
   git clone https://github.com/ThePaulMcBride/dotfiles.git ~/dotfiles
   ```

2. Run the initial build:

   ```sh
   nix run nix-darwin -- switch --flake ~/dotfiles#<hostname>
   ```

   For example, `~/dotfiles#carbon` for the personal Mac or `~/dotfiles#neon` for the work Mac.

3. Open 1Password, sign in, and enable the SSH agent (Settings > Developer > SSH Agent). The git config rewrites all GitHub HTTPS URLs to SSH and enables commit signing via `op-ssh-sign`, so 1Password must be configured before the next step.

4. Run the build again to ensure everything completes cleanly with SSH available:

   ```sh
   sudo darwin-rebuild switch --flake ~/dotfiles#<hostname>
   ```

5. Switch the repo remote to SSH:

   ```sh
   git -C ~/dotfiles remote set-url origin git@github.com:ThePaulMcBride/dotfiles.git
   ```

## Fresh NixOS Setup

```sh
sudo nixos-rebuild switch --flake ~/dotfiles#argon
```

## Day-to-Day Usage

After the initial setup, shell aliases are available:

```sh
darwin-switch        # Rebuild macOS config (auto-detects hostname)
darwin-switch-home   # Rebuild with carbon config
darwin-switch-work   # Rebuild with neon config
nix-switch           # Rebuild NixOS config
nix-update           # Update flake inputs
nix-check            # Lint and evaluate all hosts without building them
```

## Validation

From the repository root, run `nix run --no-update-lock-file .#nix-check` or use the `nix-check` shell command.
Stage new files first so Git and Nix can see them.

The command checks formatting on Nix files changed since the branch split from `main`.
For a stacked PR, pass the parent branch: `nix-check work/first-change`.
Statix, deadnix and ShellCheck check the repository. Deadnix skips the generated hardware configuration.
The final step evaluates all three hosts without activating them.

GitHub Actions runs the same checks on pull requests and pushes to `main`.

## Structure

```
dotfiles/          # Application configs (git, nvim, zsh, ghostty, pi, opencode, etc.)
hosts/             # Per-machine host definitions
modules/           # Reusable Nix modules
scripts/           # Shell scripts installed via Home Manager
flake.nix          # Flake entry point
```

## Shared Agent Skills

Cross-agent skills live in:

```sh
dotfiles/agents/skills
```

They are installed to:

```sh
~/.agents/skills
```

Pi consumes these directly, and other agent configs can reference or mirror them.

## Secrets

Some tools require API keys or tokens that should not be committed to git.
Create a secrets file at `~/.config/zsh/secrets`:

```sh
# Obsidian vault path (used by the Obsidian MCP server)
export OBSIDIAN_VAULT_PATH=""
```

This file is sourced automatically by `.zshrc` if it exists.
