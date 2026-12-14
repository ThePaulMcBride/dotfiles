{ pkgs, ... }:
let
  amps = import ../../pkgs/guitar-amps.nix { inherit pkgs; };
  caps = pkgs.callPackage ../../pkgs/openrig-caps.nix { };
  plugins = package: names:
    pkgs.lib.mapAttrs' (format: name: {
      name = ".${format}/${name}.${format}";
      value.source = "${package}/lib/${format}/${name}.${format}";
    }) names;
in
{
  home.packages = builtins.attrValues amps;

  home.file =
    plugins amps.soundshed-guitar {
      clap = "SoundshedGuitar";
      lv2 = "Soundshed Guitar";
      vst3 = "Soundshed Guitar";
    }
    // plugins amps.tone3000 {
      clap = "TONE3000";
      lv2 = "TONE3000";
      vst3 = "TONE3000";
    }
    // {
      ".lv2/calf.lv2".source = "${pkgs.calf}/lib/lv2/calf.lv2";
      ".lv2/gxts9.lv2".source = "${pkgs.guitarix}/lib/lv2/gxts9.lv2";
      ".lv2/mod-caps-Noisegate.lv2".source = "${caps}/lib/lv2/mod-caps-Noisegate.lv2";
      ".lv2/mod-caps-Plate.lv2".source = "${caps}/lib/lv2/mod-caps-Plate.lv2";
    };

  xdg.configFile."TONE3000/Presets/Factory" = {
    source = "${amps.tone3000}/share/tone3000/factory-presets";
    recursive = true;
  };
}
