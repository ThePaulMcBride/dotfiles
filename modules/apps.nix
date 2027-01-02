{ lib, pkgs, ... }:
{

  config = {
    environment.systemPackages = with pkgs; [
      alacritty
      capnproto
      delta
      difftastic
      fd
      fnm
      imagemagick
      kondo
      lazydocker
      nixfmt
      protobuf
      ripgrep
      stripe-cli
      tree-sitter
      zsh
      zsh-completions
    ];

    environment.systemPath = lib.mkAfter [
      "/Applications/1Password.app/Contents/MacOS"
      "/usr/local/opt/v8@3.15/bin"
      "/usr/local/sbin"
    ];

    environment.variables.EDITOR = "nvim";
    environment.variables.HOMEBREW_NO_ANALYTICS = "1";
    environment.variables.HOMEBREW_NO_ENV_HINTS = "1";
    environment.variables.OPENTUI_NOTIFICATION_PROTOCOL = "osc9";

    homebrew = {
      enable = true;

      onActivation = {
        autoUpdate = true;
        upgrade = true;
        cleanup = "zap";
      };

      masApps = { };

      brews = [
        "bacon"
        "mise"
        "gh"
        "k9s"
        "pi-coding-agent"
        "watch"
      ];

      casks = [
        "1password"
        "brave-browser"
        "cap"
        "discord"
        "docker-desktop"
        "firefox"
        "font-jetbrains-mono-nerd-font"
        "ghostty"
        "postman"
        "raycast"
        "slack"
        "tableplus"
        "visual-studio-code"
        "zed"
        "zen"
        "zoom"
        "obsidian"
      ];
    };
  };
}
