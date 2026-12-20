{ dotfiles, user, ... }:
{
  imports = [
    ./profile.nix
  ];

  home.homeDirectory = user.homeDirectory;

  home.file = {
    ".config/ghostty/config".source = dotfiles.sourceFile "ghostty/config";
    ".config/ghostty/themes".source = dotfiles.repoLink "ghostty/themes";
  };
}
