{ nixpkgsTower, homeManagerTower }:
let
  linuxPkgs = import nixpkgsTower { system = "x86_64-linux"; };
  macPkgs = import nixpkgsTower { system = "aarch64-darwin"; };
  inherit (linuxPkgs) lib;
  target = "hyprland-session.target";
  evaluateHome = pkgs: extra: (import (homeManagerTower + "/modules") {
    inherit pkgs;
    configuration = {
      imports = [ ./default.nix extra ];
      home = {
        username = "fixture";
        homeDirectory = if pkgs.stdenv.hostPlatform.isDarwin then "/Users/fixture" else "/home/fixture";
        stateVersion = "26.05";
      };
    };
  }).config;
  linux = evaluateHome linuxPkgs { wayland.systemd.target = target; };
  wrongTarget = evaluateHome linuxPkgs { wayland.systemd.target = "graphical-session.target"; };
  mac = evaluateHome macPkgs { };
  desktopIds = [ "org.pulseaudio.pavucontrol" "blueman-manager" "workstation-network" "workstation-session" ];
  desktopPath = id: "applications/${id}.desktop";
  applet = "dbus-1/services/org.blueman.Applet.service";
  forcedEntry = id: let
    path = desktopPath id;
    entry = linux.home.file."${linux.xdg.dataHome}/${path}";
  in entry.force && lib.hasSuffix "/share/${path}" entry.source;
  attached = unit: unit.Unit.PartOf == [ target ] && unit.Install.WantedBy == [ target ];
  linuxUnits = linux.systemd.user.services;
  polkit = linuxUnits.polkit-gnome;
  idle = linux.services.hypridle.settings;
  hyprctl = lib.getExe' linux.wayland.windowManager.hyprland.package "hyprctl";
  dpms = action: "${hyprctl} eval 'hl.dispatch(hl.dsp.dpms({ action = \"${action}\" }))'";
  nixos = (import (nixpkgsTower + "/nixos/lib/eval-config.nix") {
    system = "x86_64-linux";
    modules = [ ../desktop-input/nixos-companion.nix {
      services.desktopManager.gnome.enable = true;
      services.displayManager.gdm.enable = true;
    } ];
  }).config;
in
assert lib.all forcedEntry desktopIds;
assert lib.all (id: !(mac.xdg.dataFile ? ${desktopPath id})) desktopIds;
assert linux.xdg.dataFile.${applet}.force && !(mac.xdg.dataFile ? ${applet});
assert !(linux.systemd.user.services ? blueman-applet);
assert attached linux.systemd.user.services.hypridle;
assert linux.services.polkit-gnome.enable && attached polkit && polkit.Unit.After == [ target ];
assert polkit.Service.ExecStart == [ "${linuxPkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1" ];
assert !linux.services.hyprpolkitagent.enable && !(linuxUnits ? hyprpolkitagent);
assert !(linuxUnits ? workstation-polkit);
# The pinned HM module throws on failed assertions before exposing config.
assert !(builtins.tryEval (builtins.deepSeq wrongTarget.assertions true)).success;
assert !mac.services.hypridle.enable && !mac.services.polkit-gnome.enable && !mac.programs.hyprlock.enable;
assert linux.xdg.configFile."hypr/hypridle.conf".force && linux.xdg.configFile."hypr/hyprlock.conf".force;
assert idle == {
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
assert nixos.security.pam.services.hyprlock.rules.auth.unix.enable;
assert nixos.programs.hyprland.enable && nixos.services.desktopManager.gnome.enable && nixos.services.displayManager.gdm.enable;
assert !nixos.programs.hyprlock.enable && !nixos.services.hypridle.enable;
true
