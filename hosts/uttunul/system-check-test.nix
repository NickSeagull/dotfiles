# Pasar los mismos argumentos que a system-check.nix; no construye ni activa el sistema.
{ pkgs, tower, mac, expectedKernel }:
let
  check = config: (import ./system-check.nix { inherit pkgs mac expectedKernel; tower = config; }).drvPath;
  rejects = name: overrides:
    if !(builtins.tryEval (check (pkgs.lib.recursiveUpdate tower overrides))).success then
      true
    else
      throw "uttunul system: regresión aceptada: ${name}";
in
builtins.seq (check tower) (
  assert rejects "autologin" { services.displayManager.autoLogin.enable = true; };
  assert rejects "sin GNOME" { services.desktopManager.gnome.enable = false; };
  assert rejects "sin GDM" { services.displayManager.gdm.enable = false; };
  assert rejects "arquitectura incorrecta" { nixpkgs.hostPlatform.system = "aarch64-linux"; };
  assert rejects "pin incorrecto" { system.nixos.revision = null; };
  assert rejects "raíz del laboratorio" { fileSystems."/".device = "/dev/disk/by-label/lab-root"; };
  assert rejects "kernel distinto" {
    boot.kernelPackages.kernel = expectedKernel.overrideAttrs (_: { name = "kernel-de-regresion"; });
  };
  assert rejects "cambio de ruta del perfil que rompe la transición en vivo" { home-manager.useUserPackages = true; };
  assert rejects "segundo activador HM" { systemd.user.services.home-manager.enable = true; };
  assert rejects "TCP/22 global" { networking.firewall.allowedTCPPorts = [ 22 ]; };
  assert rejects "TCP/22 en rango global" { networking.firewall.allowedTCPPortRanges = [{ from = 20; to = 23; }]; };
  assert rejects "sin autenticación SSH de la instalación" { services.openssh.settings.PasswordAuthentication = false; };
  assert rejects "captura Kanata" { services.kanata.enable = true; };
  assert rejects "segundo compositor" { programs.hyprland.package = tower.programs.hyprland.package // { drvPath = "/otro-compositor.drv"; }; };
  assert rejects "segundo portal" { programs.hyprland.portalPackage = tower.programs.hyprland.portalPackage // { drvPath = "/otro-portal.drv"; }; };
  true
)
