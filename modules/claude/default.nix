{
  config,
  lib,
  pkgs,
  pkgs-unstable,
  inputs,
  ...
}: let
  # Out-of-store symlinks: versioned here and live without a rebuild.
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

  # Desktop app. Its Code tab normally downloads its own claude binary into
  # ~/.config/Claude/claude-code/; the flake patches in CLAUDE_CODE_LOCAL_BINARY
  # so it runs the same claude-code as the CLI instead. Both then read the same
  # ~/.claude/{settings.json,CLAUDE.md,skills} and /etc/claude-code managed
  # settings. No keyring: like the CLI's ~/.claude/.credentials.json, the app's
  # login stays in a user-only file (~/.config/Claude), Electron's "basic" store.
  claude-desktop = inputs.claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop.override {
    claude-code = config.programs.claude-code.finalPackage;
    commandLineArgs = "--password-store=basic";
  };
in {
  programs.claude-code = {
    enable = true;
    package = pkgs-unstable.claude-code;
  };

  # settings.json is linked directly, not via home.file: Claude Code saves it
  # (/effort, /model, /config) by writing a temp file next to the link's
  # target, and home.file's chain of links puts that target in the read-only
  # /nix/store. Runs after linkGeneration, which removes the old home.file link.
  home.activation.claudeSettingsLink = lib.hm.dag.entryAfter ["linkGeneration"] ''
    dest="$HOME/.claude/settings.json"
    if [ -e "$dest" ] && [ ! -L "$dest" ]; then
      warnEcho "$dest is a regular file; not replacing it with a link to ${src}/settings.json"
    else
      run mkdir -p "$HOME/.claude"
      run ln -sfn "${src}/settings.json" "$dest"
    fi
  '';

  home.file = {
    ".claude/CLAUDE.md".source = link "${src}/CLAUDE.md";
    # Link skills one by one: ~/.claude/skills/synced/ belongs to claude.ai.
    ".claude/skills/nixos".source = link "${src}/skills/nixos";
    ".claude/skills/deval".source = link "${src}/skills/deval";
  };

  home.packages = [
    cw
    claude-desktop
    pkgs-unstable.gh
  ];
}
