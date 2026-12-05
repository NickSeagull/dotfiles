{ config, lib, pkgs, ... }:
let
  swaync = pkgs.swaynotificationcenter;
  target = "hyprland-session.target";
  hyprland = config.wayland.windowManager.hyprland;
  workstationNotifications = pkgs.writeShellScriptBin "workstation-notifications" ''
    exec ${config.services.swaync.package}/bin/swaync-client --toggle-panel
  '';
  notificationsDesktopEntry = pkgs.makeDesktopItem {
    name = "workstation-notifications";
    desktopName = "Notificaciones";
    comment = "Abre o cierra el historial y los controles de No molestar";
    exec = "${config.home.profileDirectory}/bin/workstation-notifications";
    icon = "preferences-system-notifications";
    terminal = false;
    categories = [ "Utility" ];
    notShowIn = [ "GNOME" ];
  };
in
lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
  assertions = [
    {
      assertion = config.wayland.systemd.target == target;
      message = "desktop-notifications requires wayland.systemd.target = \"${target}\" so Swaync does not start in GNOME.";
    }
    {
      assertion = hyprland.enable && hyprland.configType == "lua";
      message = "desktop-notifications requires the Home Manager Hyprland module with configType = \"lua\".";
    }
  ];

  # Place new top-layer popups below existing fullscreen windows, leaving history intact.
  wayland.windowManager.hyprland.extraConfig = lib.mkAfter ''
    hl.config({ layers = { allow_new_top_layers_over_existing_fullscreen = false } })
  '';

  services.swaync = {
    enable = true;
    package = pkgs.symlinkJoin {
      pname = "swaync-hyprland-session";
      inherit (swaync) version meta passthru;
      paths = [ swaync ];
      # Let the Hyprland target, not D-Bus requests from another session, start Swaync.
      postBuild = ''
        rm "$out/share/dbus-1/services/org.erikreider.swaync.service" \
           "$out/share/dbus-1/services/org.erikreider.swaync.cc.service"
      '';
    };
    style = ./style.css;
    settings = {
      positionX = "right";
      positionY = "top";
      layer = "top";
      control-center-layer = "overlay";
      layer-shell = true;
      cssPriority = "user";
      control-center-margin-top = 8;
      control-center-margin-right = 12;
      control-center-margin-bottom = 8;
      control-center-width = 420;
      notification-window-width = 420;
      notification-inline-replies = false;
      notification-2fa-action = false;
      keyboard-shortcuts = true;
      text-empty = "No hay notificaciones";
      widgets = [ "title" "dnd" "notifications" ];
      widget-config = {
        title = {
          text = "Notificaciones";
          clear-all-button = true;
          button-text = "Borrar todo";
        };
        dnd.text = "No molestar";
      };
    };
  };

  xdg.configFile."swaync/config.json".force = true;
  xdg.configFile."swaync/style.css".force = true;

  home.packages = [ workstationNotifications ];
  xdg.dataFile."applications/workstation-notifications.desktop" = {
    source = "${notificationsDesktopEntry}/share/applications/workstation-notifications.desktop";
    force = true;
  };
}
