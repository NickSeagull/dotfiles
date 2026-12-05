{ config, lib, pkgs, ... }:
let
  spec = import ./default.nix;
  appId = "com.mitchellh.ghostty.herdr";
  shell = pkgs.writeShellScript "hyprland-herdr-or-shell" ''
    ${lib.getExe config.programs.herdr.package} || exec ${lib.getExe config.programs.zsh.package} -l
  '';
  openTerminal = pkgs.writeShellScript "hyprland-open-terminal" ''
    ${lib.getExe config.programs.ghostty.package} --class=${appId} -e ${shell} ||
      exec ${lib.getExe pkgs.foot} --app-id=${appId} ${shell}
  '';
  hyprland = import ./hyprland.nix {
    inherit (spec) intent;
    deferred = builtins.removeAttrs spec.hyprland.deferred [ "showHerdr" ];
    openLauncher.command = "${config.home.profileDirectory}/bin/workstation-apps";
    showHerdr = {
      inherit appId;
      command = toString openTerminal;
    };
  };
in
{
  imports = [
    ../desktop-launcher
    ../desktop-bar
    ../desktop-notifications
    ../desktop-session
    ../desktop-controls
    ../desktop-appearance
    ../desktop-validation
  ];

  wayland.systemd.target = "hyprland-session.target";
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    systemd = {
      enable = true;
      variables = [ "DISPLAY" "HYPRLAND_INSTANCE_SIGNATURE" "WAYLAND_DISPLAY" "XDG_CURRENT_DESKTOP" "XDG_SESSION_TYPE" ];
      enableXdgAutostart = false;
    };
    extraConfig = lib.concatStringsSep "\n" [ hyprland.lua (builtins.readFile ../desktop-appearance/hyprland.lua) ''
      hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
    '' ];
  };
  xdg.configFile."hypr/hyprland.lua".force = true;
}
