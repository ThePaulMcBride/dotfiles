{ pkgs, user, ... }:
let
  nvd-gen-diff = pkgs.writeShellScriptBin "nvd-gen-diff"
    (builtins.readFile ../scripts/nvd-gen-diff.sh);
in {
  environment.systemPackages = with pkgs; [
    appimage-run
    bat
    brave
    discord
    docker
    eza
    fastfetch
    fluxcd
    fzf
    # gearlever
    gcc
    gh
    ghostty
    go
    git
    # handbrake # Temporarily disabled: its FFmpeg patch fails against the locked Nixpkgs version.
    helix
    jujutsu
    just
    kind
    kubectl
    lazygit
    lact
    makemkv
    mise
    neovim
    nodejs
    nvd
    nvd-gen-diff
    obsidian
    ollama
    opencode
    pi-coding-agent
    quiver-launcher
    transmission_4-gtk
    rustup
    starship
    # stremio-linux-shell
    talosctl
    thunderbird
    unzip
    wl-clipboard
    yarn
    yazi
    zellij
    zoxide
  ];

  programs.firefox.enable = true;
  programs.zsh.enable = true;
  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ user.name ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
}
