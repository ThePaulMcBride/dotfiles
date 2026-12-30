{
  config,
  pkgs,
  user,
  ...
}:
{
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
    (writeShellApplication {
      name = "nvd-gen-diff";
      runtimeInputs = [
        coreutils
        gnused
        nvd
        config.nix.package
      ];
      text = builtins.readFile ../scripts/nvd-gen-diff.sh;
    })
    obsidian
    ollama
    opencode
    pi-coding-agent
    (callPackage ../pkgs/quiver-launcher.nix { })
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
