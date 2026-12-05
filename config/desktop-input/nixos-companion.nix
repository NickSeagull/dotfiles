{ config, ... }:
{
  # Register a second session. Do not remove the independent GNOME fallback.
  programs.hyprland.enable = true;
  security.pam.services.hyprlock = { };
  assertions = [ {
    assertion = config.services.desktopManager.gnome.enable && config.services.displayManager.gdm.enable;
    message = "Hyprland companion mode requires retaining GNOME and GDM.";
  } ];
}
