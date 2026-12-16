{ lib, pkgs, ... }:
{
  networking.networkmanager.enable = true;
  programs.ssh.askPassword = lib.mkForce "${pkgs.seahorse}/libexec/seahorse/ssh-askpass";

  services = {
    udev.packages = [ pkgs.gnome-settings-daemon ];
    xserver.enable = true;
    displayManager.gdm.enable = true;
    desktopManager.gnome.enable = true;
    desktopManager.plasma6.enable = true;
  };
}
