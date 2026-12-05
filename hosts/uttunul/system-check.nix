{ pkgs, tower, mac, expectedKernel }:
let
  inherit (pkgs) lib;
  require = condition: message: if condition then true else throw "uttunul system: ${message}";
  lock = builtins.fromJSON (builtins.readFile ../../flake.lock);
  towerNixpkgs = lock.nodes.${lock.nodes.${lock.root}.inputs.nixpkgs-tower}.locked.rev;
  inherit (tower) boot fileSystems networking services;
  hm = tower.home-manager;
  nick = hm.users.nick;
  hyprland = tower.programs.hyprland;
  homeHyprland = nick.wayland.windowManager.hyprland;
  displayManager = services.displayManager;
  firewall = networking.firewall;
  ssh = services.openssh;
  mountMatches = mount: device: fsType:
    (fileSystems.${mount}.device or null) == "/dev/disk/by-uuid/${device}"
    && fileSystems.${mount}.fsType == fsType;
  sameDerivation = left: right: left != null && right != null && left.drvPath == right.drvPath;
  opensSsh = rules: builtins.elem 22 rules.allowedTCPPorts || builtins.any (
    range: range.from <= 22 && range.to >= 22
  ) rules.allowedTCPPortRanges;
  hasKanata = name: lib.hasInfix "kanata" (lib.toLower name);
in
assert require (tower.nixpkgs.hostPlatform.system == "x86_64-linux"
  && tower.system.nixos.revision == towerNixpkgs) "se requiere x86_64-linux con el pin nixpkgs de la torre";
assert require (tower.system.stateVersion == "26.11" && nick.home.stateVersion == "26.05")
  "conservar las versiones de compatibilidad instaladas";
assert require (mountMatches "/" "52400cbb-361b-445e-8d41-93dffb768f95" "ext4"
  && mountMatches "/boot" "7329-F2C0" "vfat"
  && builtins.elem "fmask=0077" fileSystems."/boot".options
  && builtins.elem "dmask=0077" fileSystems."/boot".options
  && map (swap: swap.device) tower.swapDevices == [ "/dev/disk/by-uuid/57cbd113-76a3-470d-82e9-eea0632e34c7" ])
  "conservar raíz, EFI y swap de la instalación, no los del laboratorio";
assert require (boot.loader.systemd-boot.enable && boot.loader.efi.canTouchEfiVariables
  && sameDerivation boot.kernelPackages.kernel expectedKernel && !services.qemuGuest.enable)
  "conservar el arranque EFI y el kernel del pin de la torre sin servicios del laboratorio";
assert require (services.desktopManager.gnome.enable && displayManager.gdm.enable
  && hyprland.enable && homeHyprland.enable
  && builtins.elem "hyprland" (lib.concatMap (p: p.providedSessions or [ ]) displayManager.sessionPackages))
  "mantener GNOME/GDM y registrar Hyprland como sesión alternativa";
assert require (!displayManager.autoLogin.enable && !services.greetd.enable
  && tower.security.pam.services.hyprlock.rules.auth.unix.enable && !tower.programs.hyprlock.enable)
  "sin autologin ni greetd; PAM de Hyprlock en NixOS y configuración manual en Home Manager";
assert require (!services.kanata.enable && !(builtins.any hasKanata (
  builtins.attrNames tower.systemd.services ++ builtins.attrNames tower.systemd.user.services
))) "no habilitar captura Kanata a nivel del sistema";
assert require (networking.networkmanager.enable && networking.nftables.enable
  && networking.nftables.checkRuleset && firewall.enable && !services.tailscale.enable
  && ssh.enable && !ssh.openFirewall && ssh.ports == [ 22 ]
  && ssh.settings.PasswordAuthentication == true && ssh.settings.PermitRootLogin == "no")
  "conservar NetworkManager y SSH LAN con firewall nftables validado, contraseña permitida y root prohibido";
# La ACL nftables privada se comprueba por separado en acceso y durante el preflight.
assert require (!opensSsh firewall && !(builtins.any opensSsh (builtins.attrValues firewall.interfaces))
  && builtins.all (interface: interface == "lo") firewall.trustedInterfaces)
  "no abrir TCP/22 globalmente ni ampliar el acceso con excepciones por interfaz";
assert require (hm.useGlobalPkgs && !hm.useUserPackages && !hm.startAsUserService
  && tower.users.users.nick.isNormalUser && tower.users.users.nick.uid == 1000
  && nick.home.username == "nick" && nick.home.homeDirectory == "/home/nick"
  && tower.systemd.services.home-manager-nick.enable
  && tower.systemd.services.home-manager-nick.serviceConfig.User == "nick"
  && !(tower.systemd.user.services.home-manager.enable or false))
  "home-manager-nick debe ser el único activador integrado y conservar el perfil de usuario";
assert require (sameDerivation hyprland.package homeHyprland.finalPackage
  && sameDerivation hyprland.portalPackage homeHyprland.finalPortalPackage)
  "GDM y Home Manager deben compartir las derivaciones efectivas de Hyprland y su portal";
pkgs.runCommand "uttunul-system-contract" { } ''touch "$out"''
