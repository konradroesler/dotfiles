# Machine

- NixOS with flakes and home-manager. The whole system is defined in the flake at `~/.dotfiles` (host `wayland`). The `nixos` skill covers how to change it.
- Don't install software imperatively: no `apt`, `pip install --user`, `npm -g`, `nix profile install` or `nix-env -i`.
- For a tool that isn't installed, use it for one command with `nix shell nixpkgs#<pkg> -c <cmd>`, or `nix run nixpkgs#<pkg>`. Find the package name with `nix search nixpkgs <term>`.
- Per-project toolchains belong in that project (`flake.nix` dev shell, or `shell.nix`), not in the system config.
- Never activate a system or home generation (`nixos-rebuild switch`, `nh os switch`, ...). Build it, then tell me to switch.

# Environment

- Shell: zsh. Terminal: foot. Multiplexer: tmux (prefix C-a). WM: Hyprland (Lua config). Editor: Neovim.
- Repos live in `~/repos`, scratch and uni work in `~/desk`.
