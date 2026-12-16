{ config, user, ... }:
let
  root = ../../dotfiles;
  checkout = "${config.home.homeDirectory}/dotfiles/dotfiles";

  sourceFile = rel:
    let path = root + "/${rel}";
    in if builtins.pathExists path then path
       else throw "Missing dotfile source: dotfiles/${rel}";

  # Check the flake snapshot even when linking to the editable checkout.
  repoLink = rel:
    builtins.seq (sourceFile rel) (config.lib.file.mkOutOfStoreSymlink "${checkout}/${rel}");
in
{
  imports = [ ./coding-agents.nix ];

  _module.args.dotfiles = { inherit sourceFile repoLink; };

  home.username = user.name;
  home.stateVersion = "24.05";

  programs.home-manager.enable = true;

  home.file = {
    ".config/alacritty".source = sourceFile "alacritty";
    ".config/git".source = sourceFile "git";
    ".config/jj".source = repoLink "jj";
    ".config/nvim".source = repoLink "nvim";
    ".config/starship.toml".source = sourceFile "starship/starship.toml";
    ".config/zellij".source = sourceFile "zellij";
    ".zshenv".source = sourceFile "zsh/.zshenv";
    ".config/zsh/.zshrc".source = sourceFile "zsh/.zshrc";
    ".config/zsh/path".source = sourceFile "zsh/path";
    ".config/helix".source = sourceFile "helix";
  };
}
