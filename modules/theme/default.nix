_: {
  # System-wide dark preference: read by xdg-desktop-portal-gtk (Settings
  # portal), so Firefox, Electron and libadwaita apps follow it.
  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  # GTK3 apps don't read color-scheme; give them the dark Adwaita variant.
  gtk = {
    enable = true;
    gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
  };
}
