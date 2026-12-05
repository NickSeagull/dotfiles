{ lib, ... }:

{
  imports = [ ../../config/desktop-input/nixos-companion.nix ];

  services = {
    displayManager.gdm.enable = true;
    desktopManager.gnome.enable = true;

    xserver.xkb = {
      layout = "us";
      variant = "intl";
    };

    printing.enable = true;
    pulseaudio.enable = false;
    pipewire = {
      enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
      pulse.enable = true;
    };
  };

  console.keyMap = "us-acentos";
  hardware.bluetooth.enable = true;
  programs.firefox.enable = true;
  security.rtkit.enable = true;

  # Let NixOS expose both desktops' backends instead of exporting a Hyprland-only portal directory.
  home-manager.users.nick.xdg.portal.enable = lib.mkForce false;
}
