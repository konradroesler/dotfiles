# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{
  lib,
  pkgs,
  username,
  ...
}: {
  imports =
    [
      # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ]
    ++ lib.forEach [
      /boot.nix
      /claude.nix
      /environment.nix
      /fonts.nix
      /misc.nix
      /network.nix
      /nh.nix
      /nix.nix
      /pipewire.nix
      /programs.nix
      /security.nix
      /services.nix
      /shenanigans
      /steam.nix
      /system.nix
      # /virtualisation.nix
      /wayland.nix
      /greetd.nix
    ] (x: ./. + "../../../system" + x);

  users.users.${username} = {
    isNormalUser = true;
    description = username;
    shell = pkgs.zsh;
    extraGroups = ["networkmanager" "wheel" "kvm"];
  };

  nixpkgs.config.allowUnfree = true;
}
