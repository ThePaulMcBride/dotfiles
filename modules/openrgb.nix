{ config, lib, ... }:
let
  cfg = config.services.hardware.openrgb;
  board = "ASUS TUF GAMING B850-PLUS WIFI";
  header = zone: size: "--device '${board}' --zone ${toString zone} --size ${toString size}";

  # Catppuccin Macchiato, in RGB order. Direct mode needs pre-scaled colours.
  brightness = 25; # percent
  mauve = [
    198
    160
    246
  ];
  lavender = [
    183
    189
    248
  ];
  blue = [
    138
    173
    244
  ];
  channel =
    value:
    let
      scaled = builtins.floor (value * brightness / 100.0 + 0.5);
    in
    lib.fixedWidthString 2 "0" (lib.toHexString scaled);
  # Three evenly spaced positions per transition, excluding the next stop.
  fade =
    from: to:
    lib.genList (
      step:
      lib.concatStrings (lib.zipListsWith (a: b: channel (((3 - step) * a + step * b) / 3.0)) from to)
    ) 3;
  gradient = fade mauve lavender ++ fade lavender blue ++ fade blue lavender ++ fade lavender mauve;
in
{
  services.hardware.openrgb = {
    enable = true;
    motherboard = "amd";
  };

  # The RGB controller loses its colours during sleep, but the server stays running.
  powerManagement.resumeCommands = ''
    ${config.systemd.package}/bin/systemctl --no-block try-restart openrgb.service
  '';

  # The fans and shroud share header 1. The front fans use all 12 positions.
  systemd.services.openrgb.serviceConfig.ExecStart = lib.mkForce (
    "${lib.getExe cfg.package} --server --server-port ${toString cfg.server.port} --server-host ${cfg.server.host}"
    + " ${header 2 0} ${header 3 0} ${header 1 (builtins.length gradient)}"
    + " --mode Direct --color ${lib.concatStringsSep "," gradient}"
  );
}
