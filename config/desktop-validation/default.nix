{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    home.packages = [
      (pkgs.writeShellApplication {
        name = "workstation-desktop-smoke";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.jq
          pkgs.systemd
          config.wayland.windowManager.hyprland.package
        ];
        text = builtins.readFile ./smoke.sh;
      })
    ];
  };
}
