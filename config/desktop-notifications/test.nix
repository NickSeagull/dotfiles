# Evaluate with the tower pins; returns the effective settings for schema validation.
{ nixpkgs, homeManager }:
let
  mkHome = system: modules: (import (homeManager + "/modules") {
    pkgs = import nixpkgs { inherit system; };
    configuration = {
      imports = [ ./default.nix ] ++ modules;
      home = {
        username = "fixture";
        homeDirectory = if system == "aarch64-darwin" then "/Users/fixture" else "/home/fixture";
        stateVersion = "26.05";
      };
    };
  }).config;

  target = "hyprland-session.target";
  hyprland = {
    wayland.windowManager.hyprland = {
      enable = true;
      configType = "lua";
    };
  };
  linux = mkHome "x86_64-linux" [ hyprland { wayland.systemd.target = target; } ];
  invalid = mkHome "x86_64-linux" [ hyprland ];
  mac = mkHome "aarch64-darwin" [];
  service = linux.systemd.user.services.swaync;
  desktopPath = "applications/workstation-notifications.desktop";
  entry = linux.xdg.dataFile.${desktopPath};
  noWrongTarget = !(builtins.tryEval invalid.services.swaync.enable).success;
  notificationPackages = home: builtins.filter
    (package: (package.pname or package.name) == "workstation-notifications")
    home.home.packages;
in
assert linux.services.swaync.enable;
assert service.Unit.PartOf == [ target ];
assert service.Unit.After == [ target ];
assert service.Install.WantedBy == [ target ];
assert service.Service.BusName == "org.freedesktop.Notifications";
assert linux.xdg.configFile."swaync/config.json".force;
assert linux.xdg.configFile."swaync/style.css".force;
assert entry.force;
assert (builtins.match ".*/share/applications/workstation-notifications[.]desktop" entry.source) != null;
assert noWrongTarget;
assert (builtins.match ".*allow_new_top_layers_over_existing_fullscreen = false.*" linux.wayland.windowManager.hyprland.extraConfig) != null;
assert builtins.length (notificationPackages linux) == 1;
assert linux.services.swaync.settings.layer == "top";
assert linux.services.swaync.settings.control-center-layer == "overlay";
assert !linux.services.swaync.settings.notification-inline-replies;
assert !mac.services.swaync.enable;
assert !(builtins.hasAttr desktopPath mac.xdg.dataFile);
assert notificationPackages mac == [];
linux.services.swaync.settings
