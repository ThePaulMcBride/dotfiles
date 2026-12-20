{ pkgs, user, ... }:
let
  eden-emulator = pkgs.callPackage ../../pkgs/eden-emulator.nix { };
  lichii = pkgs.callPackage ../../pkgs/lichii.nix { };
  zelda64recomp = pkgs.callPackage ../../pkgs/zelda64recomp.nix { };
in {
  environment.systemPackages = with pkgs; [
    adwsteamgtk
    azahar
    cemu
    eden-emulator
    lichii
    lsfg-vk
    lsfg-vk-ui
    lutris
    mangohud
    melonds
    mgba
    steam-rom-manager
    zelda64recomp
  ];

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    gamescopeSession.enable = true;
    extraPackages = with pkgs; [ hidapi proton-ge-bin ];
  };
  programs.gamemode.enable = true;

  hardware.steam-hardware.enable = true;
  hardware.uinput.enable = true;
  users.users.${user.name}.extraGroups = [ "input" "uinput" ];

  services.udev.packages = [ pkgs.game-devices-udev-rules ];
  services.udev.extraRules = ''
    KERNEL=="uhid", MODE="0660", TAG+="uaccess", GROUP="uinput"
    # 2.4GHz/Dongle
    KERNEL=="hidraw*", ATTRS{idProduct}=="6012", ATTRS{idVendor}=="2dc8", MODE="0660", TAG+="uaccess", GROUP="input"
    # Bluetooth
    KERNEL=="hidraw*", KERNELS=="*2DC8:6012*", MODE="0660", TAG+="uaccess", GROUP="input"
  '';
}
