{ nixpkgs, homeManager }:
let
  profile = system: (import (homeManager + "/modules") {
    pkgs = import nixpkgs { inherit system; };
    configuration = {
      imports = [ ./default.nix ];
      home = {
        username = "fixture";
        homeDirectory = "/home/fixture";
        stateVersion = "26.05";
      };
    };
  }).config;

  linux = profile "x86_64-linux";
  mac = profile "aarch64-darwin";
  files = linux.xdg.configFile;
  service = linux.systemd.user.services.workstation-wallpaper;
  target = [ "hyprland-session.target" ];
  managedFiles = [ "gtk-3.0/settings.ini" "gtk-4.0/settings.ini" ];
  linuxPkgs = import nixpkgs { system = "x86_64-linux"; };
  command = builtins.head service.Service.ExecStart;
  prefix = "${linuxPkgs.lib.getExe linuxPkgs.swaybg} -i ";
in
assert builtins.length service.Service.ExecStart == 1;
assert linuxPkgs.lib.hasPrefix prefix command;
assert builtins.match "/nix/store/[^ ]+-violet-channel[.]png -m fill" (linuxPkgs.lib.removePrefix prefix command) != null;
assert !linux.services.hyprpaper.enable;
assert !(builtins.hasAttr "hyprpaper" linux.systemd.user.services);
assert !(builtins.hasAttr "hypr/hyprpaper.conf" files);
assert service.Install.WantedBy == target;
assert service.Unit.After == target;
assert service.Unit.PartOf == target;
assert service.Unit.ConditionEnvironment == "WAYLAND_DISPLAY";
assert builtins.all (name: files.${name}.force) managedFiles;
assert linux.dconf.enable;
assert linux.dconf.settings == { "org/gnome/desktop/interface".color-scheme = "prefer-dark"; };
assert linux.dconf.databases == { };
assert linux.home.pointerCursor.enable;
assert linux.home.pointerCursor.package == linuxPkgs.adwaita-icon-theme;
assert linux.home.sessionVariables.XCURSOR_THEME == "Adwaita";
assert toString linux.home.sessionVariables.XCURSOR_SIZE == "24";
assert !mac.services.hyprpaper.enable && !mac.gtk.enable;
assert mac.dconf.settings == { } && !mac.home.pointerCursor.enable;
assert !(builtins.hasAttr "workstation-wallpaper" mac.systemd.user.services);
assert builtins.all (name: !(builtins.hasAttr name mac.xdg.configFile)) managedFiles;
{
  gtk3 = files."gtk-3.0/settings.ini".text;
  gtk4 = files."gtk-4.0/settings.ini".text;
  inherit service;
}
