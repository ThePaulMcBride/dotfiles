{ pkgs, user, ... }:
let
  nvd-gen-diff = pkgs.writeShellScriptBin "nvd-gen-diff"
    (builtins.readFile ../scripts/nvd-gen-diff.sh);
in {
  environment.systemPackages = with pkgs; [
    appimage-run
    brave
    discord
    docker
    fastfetch
    fluxcd
    # gearlever
    gcc
    gh
    ghostty
    # handbrake # Temporarily disabled: its FFmpeg patch fails against the locked Nixpkgs version.
    just
    kind
    kubectl
    lact
    makemkv
    mise
    nodejs
    nvd
    nvd-gen-diff
    obsidian
    ollama
    opencode
    pi-coding-agent
    quiver-launcher
    transmission_4-gtk
    # stremio-linux-shell
    talosctl
    thunderbird
    unzip
    wl-clipboard
    yarn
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
