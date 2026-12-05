{
  pkgs,
  tower,
  mac,
}:
let
  inherit (pkgs) lib;
  require = condition: message: if condition then true else throw "desktop-validation: ${message}";
  target = "hyprland-session.target";
  programs = tower.programs;
  services = tower.services;
  userUnits = tower.systemd.user;
  hyprland = tower.wayland.windowManager.hyprland;
  links = tower.xdg.configFile;
  commands = [
    "workstation-apps"
    "workstation-herdr"
    "workstation-notifications"
    "workstation-session"
    "workstation-desktop-help"
    "workstation-desktop-smoke"
  ];
  packageNames = home: map (package: package.pname or (lib.getName package)) home.home.packages;
  requiredServices = [
    "waybar"
    "swaync"
    "polkit-gnome"
    "hypridle"
    "workstation-wallpaper"
  ];
  requiredLinks = [
    "hypr/hyprland.lua"
    "fuzzel/fuzzel.ini"
    "waybar/config"
    "waybar/style.css"
    "swaync/config.json"
    "swaync/style.css"
    "hypr/hyprlock.conf"
    "hypr/hypridle.conf"
  ];
  forced = path: (links.${path}.enable or false) && (links.${path}.force or false);
  desktopEntries = [
    "workstation-herdr"
    "workstation-notifications"
    "workstation-desktop-help"
    "workstation-network"
    "workstation-session"
    "org.pulseaudio.pavucontrol"
    "blueman-manager"
  ];
  desktopTarget =
    id:
    lib.removePrefix "${tower.home.homeDirectory}/" "${tower.xdg.dataHome}/applications/${id}.desktop";
  forcedDesktopEntry =
    id:
    builtins.any (file: file.enable && file.force && file.target == desktopTarget id) (
      builtins.attrValues tower.home.file
    );
  scoped =
    name:
    let
      unit = userUnits.services.${name} or { };
    in
    (unit.Install.WantedBy or [ ]) == [ target ]
    && (unit.Unit.PartOf or [ ]) == [ target ]
    && builtins.elem target (unit.Unit.After or [ ])
    && (unit.Service.ExecStart or "") != "";
  wallpaperExec = lib.toList (userUnits.services.workstation-wallpaper.Service.ExecStart or [ ]);
  isWallpaperRenderer = text: lib.hasInfix "hyprpaper" text || lib.hasInfix "swaybg" text;
  singleWallpaperOwner =
    builtins.length wallpaperExec == 1
    &&
      builtins.match "/nix/store/[^[:space:]]+/bin/swaybg -i /nix/store/[^[:space:]]+[.]png -m fill" (
        builtins.head wallpaperExec
      ) != null
    && !(services.hyprpaper.enable or false)
    && !(services.swaybg.enable or false)
    && !(isWallpaperRenderer (links."hypr/hyprland.lua".text or ""))
    && !(builtins.any (
      name:
      let
        exec = userUnits.services.${name}.Service.ExecStart or [ ];
      in
      name != "workstation-wallpaper"
      && (isWallpaperRenderer name || builtins.any isWallpaperRenderer (lib.toList exec))
    ) (builtins.attrNames userUnits.services));
  polkitExec = lib.toList (userUnits.services.polkit-gnome.Service.ExecStart or [ ]);
  isPolkitAgent =
    text:
    lib.hasInfix "hyprpolkitagent" text || lib.hasInfix "polkit-gnome-authentication-agent-1" text;
  singlePolkitAgent =
    polkitExec == [ "${services.polkit-gnome.package}/libexec/polkit-gnome-authentication-agent-1" ]
    && !(services.hyprpolkitagent.enable or false)
    && !(isPolkitAgent (links."hypr/hyprland.lua".text or ""))
    && !(builtins.any (
      name:
      let
        exec = userUnits.services.${name}.Service.ExecStart or [ ];
      in
      name != "polkit-gnome"
      && (name == "hyprpolkitagent" || builtins.any isPolkitAgent (lib.toList exec))
    ) (builtins.attrNames userUnits.services));
  idle = services.hypridle.settings;
  # Only DPMS is allowed: no general hooks, extra listeners or shell chains.
  allowedGeneral = {
    inhibit_sleep = 0;
    ignore_dbus_inhibit = false;
    ignore_systemd_inhibit = false;
    ignore_wayland_inhibit = false;
  };
  dpms =
    state: command:
    command
    == "${lib.getExe' hyprland.package "hyprctl"} eval 'hl.dispatch(hl.dsp.dpms({ action = \"${state}\" }))'";
  listener =
    value:
    builtins.isAttrs value
    &&
      builtins.attrNames value == [
        "ignore_inhibit"
        "on-resume"
        "on-timeout"
        "timeout"
      ]
    && !value.ignore_inhibit
    && value.timeout == 600
    && dpms "off" value.on-timeout
    && dpms "on" value.on-resume;
  listeners = lib.toList (idle.listener or [ ]);
  onlyDpms =
    builtins.all (
      key: builtins.hasAttr key allowedGeneral && idle.general.${key} == allowedGeneral.${key}
    ) (builtins.attrNames (idle.general or { }))
    && builtins.all (
      key:
      builtins.elem key [
        "general"
        "listener"
      ]
    ) (builtins.attrNames idle)
    && builtins.length listeners == 1
    && listener (builtins.head listeners);
  hasKanata = name: lib.hasInfix "kanata" (lib.toLower name);
  noKanataCapture =
    !(builtins.any hasKanata (
      builtins.attrNames userUnits.services
      ++ builtins.attrNames userUnits.sockets
      ++ builtins.attrNames tower.xdg.configFile
      ++ builtins.attrNames tower.xdg.dataFile
      ++ builtins.attrNames tower.xdg.desktopEntries
    ))
    && !(hasKanata (links."hypr/hyprland.lua".text or ""));
  linuxPackages =
    requiredServices
    ++ [
      "hyprpaper"
      "hyprpolkitagent"
      "swaybg"
      "hyprland"
      "hyprlock"
      "fuzzel"
    ]
    ++ commands;
  macAgentNames =
    builtins.attrNames (mac.launchd.agents or { })
    ++ builtins.attrNames (mac.systemd.user.services or { });
  macHasNoLinuxDesktop =
    !(builtins.any (name: builtins.elem name linuxPackages) (packageNames mac))
    && !(builtins.any (
      name: builtins.elem name linuxPackages || name == "hyprland-session"
    ) macAgentNames)
    && !(builtins.any (path: builtins.hasAttr path mac.xdg.configFile) requiredLinks)
    && !(mac.wayland.windowManager.hyprland.enable or false)
    && !(builtins.any (name: mac.programs.${name}.enable or false) [
      "fuzzel"
      "waybar"
      "hyprlock"
    ])
    && !(builtins.any (name: mac.services.${name}.enable or false) [
      "swaync"
      "hypridle"
      "hyprpolkitagent"
      "polkit-gnome"
      "hyprpaper"
      "swaybg"
    ]);
in
assert require (
  hyprland.enable
  && hyprland.configType == "lua"
  && hyprland.systemd.enable
  && !hyprland.systemd.enableXdgAutostart
  && tower.wayland.systemd.target == target
  && userUnits.targets ? hyprland-session
) "Hyprland debe poseer la sesión Lua sin autostart XDG indiscriminado";
assert require (
  programs.fuzzel.enable
  && programs.waybar.enable
  && programs.hyprlock.enable
  && services.swaync.enable
  && services.hypridle.enable
  && services.polkit-gnome.enable
) "faltan módulos del escritorio en el perfil de la torre";
assert require (builtins.all forced requiredLinks)
  "faltan enlaces de configuración habilitados y forzados";
assert require (builtins.all forcedDesktopEntry desktopEntries)
  "faltan entradas .desktop habilitadas y forzadas en home.file";
assert require (builtins.all scoped requiredServices)
  "las unidades de escritorio deben pertenecer solo al target Hyprland";
assert require singlePolkitAgent
  "polkit-gnome debe ser el único agente del perfil Hyprland, sin hyprpolkitagent";
assert require singleWallpaperOwner
  "workstation-wallpaper debe usar Swaybg con el PNG estático sin otro renderer de fondo";
assert require (
  (userUnits.services.swaync.Service.BusName or "") == "org.freedesktop.Notifications"
) "Swaync debe poseer el servicio freedesktop de notificaciones";
assert require (builtins.all (
  name: builtins.elem name (packageNames tower)
) commands) "faltan comandos de escritorio en el perfil de la torre";
assert require onlyDpms "Hypridle solo debe manejar DPMS a los 600 s respetando inhibidores";
assert require noKanataCapture "el perfil de la torre no debe conectar una captura Kanata";
assert require macHasNoLinuxDesktop "el escritorio Hyprland de la torre no debe alcanzar el Mac";
pkgs.runCommand "workstation-desktop-contract"
  {
    nativeBuildInputs = [
      pkgs.bash
      pkgs.coreutils
      pkgs.jq
    ];
  }
  ''
    bash ${./test-smoke.sh} ${./smoke.sh}
    touch "$out"
  ''
