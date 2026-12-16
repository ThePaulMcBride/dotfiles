{ dotfiles, pkgs, user, ... }:
{
  imports = [
    ./profile.nix
  ];

  home.homeDirectory = user.homeDirectory;

  home.packages = with pkgs; [
    (writeShellScriptBin "kd" (builtins.readFile ../../scripts/kd.sh))
  ];

  home.file = {
    ".config/ghostty/config".source = dotfiles.sourceFile "ghostty/config";
    ".config/ghostty/themes".source = dotfiles.repoLink "ghostty/themes";
  };
}
