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

  # The SDK starts listening before it detects the board. Use the local server
  # without starting a second hardware scan, including after a resume restart.
  systemd.services.openrgb.postStart = ''
    for attempt in {1..10}; do
      sleep 1
      if ${lib.getExe cfg.package} --nodetect --list-devices | grep -Fq '${board}'; then
        ${lib.getExe cfg.package} --nodetect \
          ${header 2 0} ${header 3 0} ${header 1 (builtins.length gradient)} \
          --mode Direct --color ${lib.concatStringsSep "," gradient}
        exit 0
      fi
    done
    echo 'OpenRGB did not detect ${board}; skipping case lighting' >&2
  '';
}
