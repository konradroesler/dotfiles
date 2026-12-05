{pkgs, ...}: let
  # SUPER+T: toggle window transparency. With the Lua config, runtime
  # changes go through `hyprctl eval` (`hyprctl keyword` is legacy-only).
  toggle_opacity = pkgs.writeShellScriptBin "toggle_opacity" ''
    opaque=$(hyprctl -j getoption decoration:active_opacity | ${pkgs.jq}/bin/jq '.float >= 1')
    if [ "$opaque" = true ]; then
      hyprctl eval 'hl.config({ decoration = { active_opacity = 0.9, inactive_opacity = 0.8 } })'
    else
      hyprctl eval 'hl.config({ decoration = { active_opacity = 1, inactive_opacity = 1 } })'
    fi
  '';

  # SUPER+SHIFT+B: show/hide waybar
  toggle_waybar = pkgs.writeShellScriptBin "toggle_waybar" ''
    if ! pkill -x waybar; then
      waybar >/dev/null 2>&1 &
    fi
  '';
in {
  home.packages = [toggle_opacity toggle_waybar];

  wayland.windowManager.hyprland = {
    enable = true;
    xwayland.enable = true;
    systemd.enable = true;
    configType = "lua";
    # Since Home Manager 26.11, extraLuaFiles could replace the
    # xdg.configFile entries below.
    # extraLuaFiles = {
    #  "config" = {
    #    content = ./config/hyprland.lua;
    #    autoLoad = true;
    #  };
    #};
  };

  xdg.configFile = {
    "hypr/hyprland.lua".source = ./hypr/hyprland.lua;
    "hypr/modules/autostart.lua".source = ./hypr/modules/autostart.lua;
    "hypr/modules/config.lua".source = ./hypr/modules/config.lua;
    "hypr/modules/keybinds.lua".source = ./hypr/modules/keybinds.lua;
    "hypr/modules/monitors.lua".source = ./hypr/modules/monitors.lua;
    "hypr/modules/windowrules.lua".source = ./hypr/modules/windowrules.lua;
    "hypr/modules/workspaces.lua".source = ./hypr/modules/workspaces.lua;
  };
}
