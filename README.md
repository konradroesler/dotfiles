# dotfiles

My NixOS setup: a single flake that describes the whole machine, from the bootloader to editor config. home-manager runs as a NixOS module, so one rebuild covers both the system and my user environment.

![Neovim in foot on Hyprland](assets/screenshots/screen_nvim.png)

## Overview

| | |
|---|---|
| OS | NixOS 26.11 (flakes, home-manager) |
| Compositor | Hyprland, configured in Lua |
| Login | greetd + tuigreet |
| Bar / launcher / notifications | Waybar, Rofi, SwayNC |
| Terminal / shell | foot, zsh with Starship, tmux |
| Editor | Neovim (plain Lua config) |
| Browser | Firefox with declarative extensions, policies and `userChrome.css` |

## Layout

```
flake.nix               inputs and the nixosConfiguration for each host
hosts/wayland/          host entry point: hardware, users, module lists
system/                 NixOS modules (boot, networking, audio, services, ...)
  shenanigans/          local site redirects (Caddy + mkcert) and a self-hosted page over Tailscale
modules/                home-manager modules, one directory per program
scripts/                small helper scripts, packaged onto PATH
assets/                 wallpapers and screenshots
```

Each host lists the modules it uses in `hosts/<host>/configuration.nix` (system) and `hosts/<host>/home.nix` (user). Adding a program means adding a directory under `modules/` and one line to the list.

Configs that are easier to keep in their native format, such as Hyprland's and Neovim's Lua files, live as plain files and are linked into place by home-manager.

## Usage

```sh
nh os build      # build and show a diff against the running system
nh os switch     # activate (use `nh os boot` + reboot for release upgrades)
nix fmt          # format with alejandra
```

Inputs are pinned in `flake.lock`. `nix flake update` moves them forward; old generations are cleaned up automatically by `nh clean`.

## Notes

- No secrets live in this repository. Anything sensitive (keys, VPN credentials, certificates) is read at runtime from outside the Nix store; [`system/shenanigans/README.md`](system/shenanigans/README.md) describes the pattern.
- `hardware-configuration.nix` is machine-specific. To use this on another machine, generate your own with `nixos-generate-config` and adjust the username in `flake.nix`.
