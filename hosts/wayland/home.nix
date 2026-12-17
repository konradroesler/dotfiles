{lib, ...}: {
  imports = lib.forEach [
    /claude
    /direnv
    /fastfetch
    /firefox
    /foot
    /openfortivpn
    /git
    /home.nix
    /hyprland
    /languages
    /neovim
    /packages.nix
    /rofi
    /starship
    /swaync
    /theme
    /tmux
    /waybar
    /wpaperd
    /zathura
    /zsh
  ] (x: ./. + "/../../modules" + x);

  # home.username / home.homeDirectory come from users.users.<name> via the
  # NixOS home-manager module.
  home.stateVersion = "24.05";

  # Let home manager install and manage itself
  programs.home-manager.enable = true;

  # Set default applications
  home.sessionVariables = {
    BROWSER = "firefox";
    EDITOR = "nvim";
    TERMINAL = "foot";
  };
}
