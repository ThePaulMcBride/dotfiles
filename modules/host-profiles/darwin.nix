{ home-manager, user, ... }:
{
  imports = [
    ../nix-core.nix
    ../nix-darwin.nix
    ../development.nix
    ../apps.nix
    ../host-users.nix
    ../nix-homebrew.nix
    home-manager.darwinModules.home-manager
    ../home-manager.nix
    ../fonts.nix
  ];

  home-manager.backupFileExtension = "bak";
  home-manager.users.${user.name}.imports = [ ../home/platform-darwin.nix ];
}
