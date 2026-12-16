{ dotfiles, ... }:
let
  inherit (dotfiles) repoLink sourceFile;
  workflow = sourceFile "agents/coding-workflow.md";
in
{
  home.file = {
    ".agents/skills".source = repoLink "agents/skills";

    ".claude/CLAUDE.md".source = workflow;
    ".claude/settings.json".source = sourceFile "claude/settings.json";

    ".config/opencode/cli.json".source = sourceFile "opencode/cli.json";
    ".config/opencode/opencode.json".source = sourceFile "opencode/opencode.json";
    ".config/opencode/AGENTS.md".source = workflow;
    ".config/opencode/agents".source = repoLink "opencode/agents";
    ".config/opencode/plugins".source = repoLink "opencode/plugins";
    ".config/opencode/skills".source = repoLink "opencode/skills";
    ".config/opencode/rules".source = repoLink "opencode/rules";

    ".pi/agent/settings.json".source = sourceFile "pi/agent/settings.json";
    ".pi/agent/mcp.json".source = sourceFile "pi/agent/mcp.json";
    ".pi/agent/APPEND_SYSTEM.md".source = workflow;
    ".pi/agent/extensions".source = repoLink "pi/agent/extensions";
  };
}
