{ pkgs, tower, mac }:
let
  packageNames = home: map (package: package.pname or package.name) home.home.packages;
  apps = packageNames tower;
  curseforgeOnlyHere = builtins.filter (name: name == "curseforge") apps == [ "curseforge" ]
    && !(builtins.elem "curseforge" (packageNames mac));
  managedApplication = tower.xdg.dataFile."applications/curseforge.desktop".force
    && tower.xdg.configFile."herdr/config.toml".force
    && tower.xdg.configFile."ghostty/config".force
    && tower.xdg.configFile."nvim/init.lua".force;
  allowedDesktopFiles = [
    "dconf/.keep"
    "hypr/.luarc.json"
    "hypr/hyprland.lua"
    "hypr/hypridle.conf"
    "hypr/hyprlock.conf"
  ];
  forbiddenPrefixes = [ "dconf/" "hypr/" "kanata/" "autostart/" "systemd/network/" ];
  hyprland = tower.wayland.windowManager.hyprland;
  desktopConfigs = builtins.filter (
    name: !(builtins.elem name allowedDesktopFiles)
      && builtins.any (prefix: pkgs.lib.hasPrefix prefix name) forbiddenPrefixes
  ) (builtins.attrNames tower.xdg.configFile);
  services = tower.systemd.user.services;
  polkitAgent = services.polkit-gnome or { };
  hyprlandTarget = [ "hyprland-session.target" ];
  scopedPolkitAgent =
    (polkitAgent.Unit.After or [ ]) == hyprlandTarget
    && (polkitAgent.Unit.PartOf or [ ]) == hyprlandTarget
    && (polkitAgent.Install.WantedBy or [ ]) == hyprlandTarget;
  forbiddenServices = builtins.filter (
    name: !(name == "polkit-gnome" && scopedPolkitAgent)
      && builtins.any (part: pkgs.lib.hasInfix part (pkgs.lib.toLower name)) [
        "hyprland" "kanata" "gnome" "networkmanager" "sshd"
      ]
  ) (builtins.attrNames services);
  effectiveDconf = pkgs.lib.filterAttrs (_: group: group != { }) tower.dconf.settings;
  allowedDconf = { "org/gnome/desktop/interface".color-scheme = "prefer-dark"; };
  check = condition: message: if condition then true else throw "uttunul apps: ${message}";
in
assert check curseforgeOnlyHere "CurseForge must be selected once on the tower and never on the Mac";
assert check managedApplication "the installed apps must retain their managed launch and configuration files";
assert check (builtins.all (name: builtins.elem name apps) [ "bitwarden-desktop" "vesktop" ])
  "Bitwarden and the agreed Discord client must be in the app profile";
assert check (pkgs.lib.unique (map toString (builtins.filter (pkg: pkgs.lib.getName pkg == "hyprland") tower.home.packages))
  == [ (toString hyprland.finalPackage) ]
  && hyprland.enable && hyprland.configType == "lua" && !hyprland.systemd.enableXdgAutostart)
  "the profile must use one Hyprland installation and its Lua session without XDG autostart";
assert check (tower.xdg.configFile."hypr/hyprland.lua".force && desktopConfigs == [ ]
  && forbiddenServices == [ ] && !tower.programs.ssh.enable)
  "the profile must not start a compositor or input owner or manage GNOME, network or SSH services or configuration";
assert check (effectiveDconf == { } || effectiveDconf == allowedDconf)
  "the only permitted dconf setting is org/gnome/desktop/interface.color-scheme = prefer-dark";
pkgs.runCommand "uttunul-apps-contract" { } "touch $out"
