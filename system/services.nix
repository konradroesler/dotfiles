{
  services.dbus.enable = true;
  # Brightness control (wayland)
  services.illum.enable = true;
  # No SSH server: nothing should be able to log in over the network.
  services.openssh.enable = false;
  services.blueman.enable = true;
  # USB
  services.devmon.enable = true;
  services.gvfs.enable = true;
  services.udisks2.enable = true;
}
