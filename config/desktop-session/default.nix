{ config, lib, pkgs, ... }:
let
  target = "hyprland-session.target";
  desktopEntries = {
    "org.pulseaudio.pavucontrol" = {
      desktopName = "Sonido";
      icon = "org.pulseaudio.pavucontrol";
      exec = lib.getExe pkgs.pavucontrol;
      categories = [ "AudioVideo" "Settings" ];
    };
    blueman-manager = {
      desktopName = "Bluetooth";
      icon = "blueman";
      exec = lib.getExe' pkgs.blueman "blueman-manager";
      categories = [ "Settings" "HardwareSettings" ];
    };
    workstation-network = {
      desktopName = "Red";
      icon = "network-wireless";
      exec = "${lib.getExe config.programs.ghostty.package} -e ${lib.getExe' pkgs.networkmanager "nmtui"}";
      notShowIn = [ "GNOME" ];
      categories = [ "Settings" "Network" ];
    };
    workstation-session = {
      desktopName = "Sesión";
      icon = "system-log-out";
      exec = lib.getExe sessionMenu;
      notShowIn = [ "GNOME" ];
      categories = [ "System" ];
    };
  };
  hyprctl = lib.getExe' config.wayland.windowManager.hyprland.package "hyprctl";
  dpms = action: "${hyprctl} eval 'hl.dispatch(hl.dsp.dpms({ action = \"${action}\" }))'";
  sessionMenu = pkgs.writeShellScriptBin "workstation-session" ''
    set -- ${lib.escapeShellArgs [
      (lib.getExe config.programs.fuzzel.package)
      (lib.getExe config.programs.hyprlock.package)
      hyprctl
      "/etc/pam.d/hyprlock"
    ]}
    ${builtins.readFile ./workstation-session.sh}
  '';
in
lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
  assertions = [ {
    assertion = config.wayland.systemd.target == target;
    message = "Desktop session tools require wayland.systemd.target = ${target}.";
  } ];

  services.polkit-gnome.enable = true;
  # The pinned module hardcodes graphical-session.target; GNOME owns its own agent.
  systemd.user.services.polkit-gnome = {
    Unit = {
      After = lib.mkForce [ target ];
      PartOf = lib.mkForce [ target ];
    };
    Install.WantedBy = lib.mkForce [ target ];
  };
  services.hypridle = {
    enable = true;
    systemdTarget = target;
    settings = {
      general = {
        ignore_dbus_inhibit = false;
        ignore_systemd_inhibit = false;
        ignore_wayland_inhibit = false;
        inhibit_sleep = 0;
      };
      listener = [ {
        timeout = 600;
        ignore_inhibit = false;
        on-timeout = dpms "off";
        on-resume = dpms "on";
      } ];
    };
  };

  programs.hyprlock = {
    enable = true;
    settings = {
      general.ignore_empty_input = true;
      background = [ {
        monitor = "";
        color = "rgb(45, 43, 85)";
      } ];
      input-field = [ {
        monitor = "";
        size = "300, 54";
        outline_thickness = 2;
        outer_color = "rgb(250, 208, 0)";
        inner_color = "rgb(30, 30, 63)";
        font_color = "rgb(255, 255, 255)";
        check_color = "rgb(179, 98, 255)";
        fail_color = "rgb(255, 98, 140)";
        fade_on_empty = false;
        placeholder_text = "Contraseña";
        fail_text = "No se pudo desbloquear";
      } ];
    };
  };
  xdg.configFile."hypr/hypridle.conf".force = true;
  xdg.configFile."hypr/hyprlock.conf".force = true;

  # Blueman 2.4.6 Manager.do_shutdown asks only a newly activated applet to quit.
  # Use session D-Bus activation without requiring the system-wide Blueman unit.
  xdg.dataFile = (lib.mapAttrs' (name: entry: let
    item = pkgs.makeDesktopItem (entry // { inherit name; });
    path = "applications/${name}.desktop";
  in lib.nameValuePair path {
    source = "${item}/share/${path}";
    force = true;
  }) desktopEntries) // {
    "dbus-1/services/org.blueman.Applet.service" = {
      force = true;
      text = ''
        [D-BUS Service]
        Name=org.blueman.Applet
        Exec=${lib.getExe' pkgs.blueman "blueman-applet"}
      '';
    };
  };
  home.packages = [ pkgs.pavucontrol pkgs.blueman sessionMenu ];
}
