{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    bat
    eza
    fzf
    git
    go
    helix
    jq
    jujutsu
    lazygit
    neovim
    (writeShellApplication {
      name = "dots";
      runtimeInputs = [
        git
        nvd
      ];
      text = builtins.readFile ../scripts/nix-host.sh;
    })
    rustup
    starship
    tuicr
    yazi
    zellij
    zoxide
  ];
}
