{
  security.rtkit.enable = true;
  security.sudo.enable = true;
  # Own PAM service for hyprlock (otherwise it falls back to /etc/pam.d/su)
  security.pam.services.hyprlock = {};
}
