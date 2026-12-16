{ config, lib, ... }:
{
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    nssmdns6 = true;
    openFirewall = true;
    # Sunshine still sets these obsolete options with mkDefault.
    publish = {
      enable = null;
      userServices = null;
    };
    settings.publish = {
      "disable-publishing" = false;
      disable-user-service-publishing = false;
      publish-addresses = true;
    };
  };

  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = true;
    applications = {
      apps = [
        {
          name = "Desktop";
          "image-path" = "desktop.png";
        }
      ] ++ lib.optional config.programs.steam.enable {
        name = "Steam Big Picture";
        "image-path" = "steam.png";
        detached = [
          "env -u XDG_ACTIVATION_TOKEN -u DESKTOP_STARTUP_ID setsid steam steam://open/bigpicture"
        ];
        "prep-cmd" = [
          {
            undo = "env -u XDG_ACTIVATION_TOKEN -u DESKTOP_STARTUP_ID setsid steam steam://close/bigpicture";
          }
        ];
      } ++ [
        {
          name = "Sleep";
          "image-path" = "desktop.png";
          detached = [ "systemctl suspend" ];
        }
        {
          name = "Reboot";
          "image-path" = "desktop.png";
          detached = [ "systemctl reboot" ];
        }
        {
          name = "Shutdown";
          "image-path" = "desktop.png";
          detached = [ "systemctl poweroff" ];
        }
      ];
    };
  };
}
