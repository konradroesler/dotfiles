{
  i18n.defaultLocale = "de_DE.UTF-8";
  time.timeZone = "Europe/Berlin";
  # Compressed swap in RAM, so big builds don't hit the OOM killer
  zramSwap.enable = true;
  system.stateVersion = "24.05";
}
