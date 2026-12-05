{ config, lib, pkgs, ... }:

let
  sessionTarget = config.wayland.systemd.target;
in
{
  programs.waybar = {
    enable = true;
    package = pkgs.waybar.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [ ./waybar-initial-submap.patch ];
    });
    systemd.enable = true;
    style = ./style.css;

    settings.main = {
      layer = "top";
      position = "top";
      height = 36;

      modules-left = [
        "hyprland/workspaces"
        "custom/apps"
        "hyprland/submap"
      ];
      modules-right = [ "clock" ];

      "hyprland/workspaces" = {
        format = "Escritorio {id}";
        active-only = true;
        all-outputs = false;
        move-to-monitor = false;
        tooltip = false;
      };

      "custom/apps" = {
        format = "Aplicaciones";
        on-click = lib.escapeShellArg "${config.home.profileDirectory}/bin/workstation-apps";
        tooltip = true;
        tooltip-format = "Abrir aplicaciones (Alt+Espacio)";
      };

      "hyprland/submap" = {
        format = "Modo: {icon}";
        always-on = false;
        tooltip = false;
        icons = {
          desktop = "Escritorio";
          resize = "Redimensionar";
          move = "Mover ventana";
          send = "Enviar ventana";
          monitor = "Monitor";
          workspace = "Mover escritorio";
        };
      };

      clock = {
        format = "{:%H:%M}";
        tooltip = false;
      };
    };
  };

  xdg.configFile."waybar/config".force = true;
  xdg.configFile."waybar/style.css".force = true;

  # HM also hooks Waybar into tray.target; this bar belongs only to Hyprland.
  systemd.user.services.waybar = {
    Unit.PartOf = lib.mkForce [ sessionTarget ];
    Install.WantedBy = lib.mkForce [ sessionTarget ];
  };
}
