{ lib, pkgs, ... }:
let
  wallpaper = pkgs.runCommand "violet-channel.png" { nativeBuildInputs = [ pkgs.librsvg ]; } ''
    rsvg-convert --output="$out" ${./violet-channel.svg}
  '';
  target = "hyprland-session.target";
in
{
  config = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    home.pointerCursor = {
      enable = true;
      package = pkgs.adwaita-icon-theme;
      name = "Adwaita";
      size = 24;
      # Enabling the GTK cursor integration would add GNOME dconf keys.
      gtk.enable = false;
    };

    # This preference also applies when the same Linux user signs into GNOME.
    dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
    gtk = {
      enable = true;
      gtk2.enable = false;
      gtk3.extraConfig = {
        gtk-application-prefer-dark-theme = true;
        gtk-icon-theme-name = "Adwaita";
      };
      gtk4.extraConfig = {
        gtk-interface-color-scheme = "dark";
        gtk-icon-theme-name = "Adwaita";
      };
    };

    # Swaybg uses Wayland shared-memory buffers and needs no GPU render node.
    systemd.user.services.workstation-wallpaper = {
      Install.WantedBy = [ target ];
      Unit = {
        Description = "Workstation static wallpaper";
        After = [ target ];
        PartOf = [ target ];
        ConditionEnvironment = "WAYLAND_DISPLAY";
      };
      Service.ExecStart = "${lib.getExe pkgs.swaybg} -i ${wallpaper} -m fill";
    };

    xdg.configFile = {
      "gtk-3.0/settings.ini".force = true;
      "gtk-4.0/settings.ini".force = true;
    };
  };
}
