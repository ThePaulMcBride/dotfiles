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
  _module.args.dotfiles = { inherit sourceFile repoLink; };

  home.username = user.name;
  home.stateVersion = "24.05";

  programs.home-manager.enable = true;

  home.file = {
    ".claude/CLAUDE.md".source = sourceFile "agents/coding-workflow.md";
    ".claude/settings.json".source = sourceFile "claude/settings.json";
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
    ".config/opencode/cli.json".source = sourceFile "opencode/cli.json";
    ".config/opencode/opencode.json".source = sourceFile "opencode/opencode.json";
    ".config/opencode/AGENTS.md".source = sourceFile "agents/coding-workflow.md";
    ".config/opencode/agents".source = repoLink "opencode/agents";
    ".config/opencode/plugins".source = repoLink "opencode/plugins";
    ".config/opencode/skills".source = repoLink "opencode/skills";
    ".config/opencode/rules".source = repoLink "opencode/rules";
    ".pi/agent/settings.json".source = sourceFile "pi/agent/settings.json";
    ".pi/agent/mcp.json".source = sourceFile "pi/agent/mcp.json";
    ".pi/agent/APPEND_SYSTEM.md".source = sourceFile "agents/coding-workflow.md";
    ".pi/agent/extensions".source = repoLink "pi/agent/extensions";
    ".agents/skills".source = repoLink "agents/skills";
  };
}
