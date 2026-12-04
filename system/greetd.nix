{
  config,
  pkgs,
  username,
  ...
}: let
  hyprland = "${config.programs.hyprland.package}/bin/start-hyprland";
in {
  # Lightweight login instead of GDM + X server (Hyprland needs neither).
  services.greetd = {
    enable = true;
    settings = {
      # On boot: straight into Hyprland (autostart then runs hyprlock).
      initial_session = {
        command = hyprland;
        user = username;
      };
      # After logging out of Hyprland: a small terminal login prompt.
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd ${hyprland}";
        user = "greeter";
      };
    };
  };

  services.libinput.enable = true;
}
