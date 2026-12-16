{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    bat
    eza
    fzf
    git
    go
    helix
    jujutsu
    lazygit
    neovim
    rustup
    starship
    yazi
    zellij
    zoxide
  ];
}
