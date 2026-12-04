---
name: nixos
description: How to change this machine's NixOS / home-manager configuration in ~/.dotfiles — installing or removing packages, adding services, programs, modules, keybinds, or any system or user setting. Use whenever a task needs something installed system-wide or a config change that should survive a rebuild, even if the user doesn't say "nix".
---

# Changing the system config (~/.dotfiles)

One flake, one host: `nixosConfigurations.wayland`. home-manager runs as a NixOS module, so one rebuild covers both system and user.

## Where things go

| Change | Where |
|---|---|
| User program / dotfile | `modules/<name>/default.nix`, then add `/<name>` to the `lib.forEach` list in `hosts/wayland/home.nix` |
| User package, no config | `modules/packages.nix` (`home.packages`) |
| System service, hardware, boot, networking | `system/<topic>.nix`, then add `/<topic>.nix` to the `lib.forEach` list in `hosts/wayland/configuration.nix` |
| System package | `system/environment.nix` (`environment.systemPackages`) |
| Hyprland | `modules/hyprland/hypr/modules/*.lua` (Lua API: `hl.bind`, `hl.dsp.*`) |
| Neovim | `modules/neovim/config/` (plain Lua, linked into place) |
| Claude Code itself | `modules/claude/` (user) and `system/claude.nix` (managed, root-owned) |

Module arguments available: `pkgs`, `pkgs-unstable` (nixos-unstable, unfree allowed), `inputs`, `config`, `lib`. System modules also get `username`, `homeDirectory`, `hostname`. Stable is nixos-26.11; use `pkgs-unstable` only when a newer version is actually needed.

Look at an existing module of the same kind before writing a new one and match its style.

## Rules

1. **`git add` every new file before building.** Flakes only see tracked files; an untracked file gives `path '…' does not exist`.
2. **Never put secrets in the repo or in Nix expressions.** The Nix store is world-readable. Reference files outside the repo at runtime instead (see `system/shenanigans/README.md` for the pattern).
3. **Build, don't switch.** Validate with:
   ```sh
   nh os build            # flake path is preconfigured (programs.nh.flake)
   ```
   Then tell the user to run `nh os switch` themselves. Activating a generation is their call.
4. Format Nix with `nix fmt` if a formatter is configured, otherwise `nix run nixpkgs#alejandra -- <files>` (the repo uses alejandra style).
5. `nix flake update <input>` changes `flake.lock` for that input only. Don't update all inputs unless asked.
6. **Run `nix` / `nh` as standalone commands** with absolute paths (`nix eval /home/konrad/.dotfiles#…`), not chained after `cd … &&`. Only commands that *start* with `nix`/`nh` are excluded from the Bash sandbox; inside it, nix fails (no daemon socket, `~/.cache/nix` read-only, `.gitmodules` masked).

## Checking what's available

```sh
nix search nixpkgs <term>                       # find a package
nix eval .#nixosConfigurations.wayland.config.<option path>   # read an option's value
```
Option documentation: `man configuration.nix` (NixOS) and `man home-configuration.nix` (home-manager).
