{
  config,
  pkgs,
  pkgs-unstable,
  ...
}: let
  # Out-of-store symlinks: versioned here, but still writable by Claude Code
  # (/config, /plugin, effort changes) and live without a rebuild.
  # Do NOT use programs.claude-code.settings / .skills = ./dir for these:
  # they produce read-only store links.
  src = "/home/konrad/.dotfiles/modules/claude";
  link = config.lib.file.mkOutOfStoreSymlink;

  # Project picker: one tmux session per project, running claude.
  cw = pkgs.writeShellScriptBin "cw" ''
    dir=$(printf '%s\n' ~/.dotfiles ~/repos/*/ ~/desk/*/ \
      | ${pkgs.fzf}/bin/fzf --prompt 'claude › ') || exit
    name=$(basename "$dir" | tr . _)
    if [ -n "$TMUX" ]; then
      tmux has-session -t "=$name" 2>/dev/null \
        || tmux new-session -d -s "$name" -c "$dir" claude
      tmux switch-client -t "=$name"
    else
      exec tmux new-session -A -s "$name" -c "$dir" claude
    fi
  '';
in {
  programs.claude-code = {
    enable = true;
    package = pkgs-unstable.claude-code;
  };

  home.file = {
    ".claude/settings.json".source = link "${src}/settings.json";
    ".claude/CLAUDE.md".source = link "${src}/CLAUDE.md";
    # Link skills one by one: ~/.claude/skills/synced/ belongs to claude.ai.
    ".claude/skills/nixos".source = link "${src}/skills/nixos";
  };

  home.packages = [
    cw
    pkgs-unstable.gh
  ];
}
