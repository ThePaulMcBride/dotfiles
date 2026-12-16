{ config, lib, pkgs, ... }:
{
  options.dotfiles.desktop.session = lib.mkOption {
    type = lib.types.enum [ "plasma" "gnome" ];
    default = "plasma";
    description = "Default Linux desktop session.";
  };

  config = {
    networking.networkmanager.enable = true;
    programs.ssh.askPassword = lib.mkForce "${pkgs.seahorse}/libexec/seahorse/ssh-askpass";

    services = {
      udev.packages = [ pkgs.gnome-settings-daemon ];
      xserver.enable = true;
      displayManager.gdm.enable = true;
      displayManager.defaultSession = lib.mkForce config.dotfiles.desktop.session;
      desktopManager.gnome.enable = true;
      desktopManager.plasma6.enable = true;
    };
  };
}
