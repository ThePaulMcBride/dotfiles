{ home-manager, user, ... }:
{
  imports = [
    ../nixos-hardware.nix
    ../nixos/desktop.nix
    ../nixos/audio.nix
    ../nixos/gaming.nix
    ../nixos/game-streaming.nix
    ../development.nix
    ../nixos-packages.nix
    ../syncthing.nix
    ../fonts.nix
    ../gc.nix
    ../openrgb.nix
    ../docker.nix
    home-manager.nixosModules.home-manager
    ../home-manager.nix
  ];

  home-manager.backupFileExtension = "bak";
  home-manager.users.${user.name}.imports = [ ../home/platform-linux.nix ];
}
