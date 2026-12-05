{ config, lib, pkgs, ... }:
let
  darwin = pkgs.stdenv.hostPlatform.isDarwin;
  settings = {
    theme = "Shades Of Purple";
    background-opacity = 1;
    font-family = "OpenMono Nerd";
    font-size = if darwin then 24 else 16;
    # Use the original editor ground and dark text over the purple selection.
    background = "#2d2b55";
    selection-background = "#b362ff";
    selection-foreground = "#1e1e3f";
  } // lib.optionalAttrs darwin {
    keybind = [ "cmd+e=unbind" "cmd+o=unbind" "cmd+p=unbind" ];
  } // lib.optionalAttrs (!darwin) {
    command = "direct:${lib.getExe config.programs.zsh.package} -l";
  };
  format = pkgs.formats.keyValue {
    listsAsDuplicateKeys = true;
    mkKeyValue = lib.generators.mkKeyValueDefault { } " = ";
  };
in
{
  home.packages = [ (pkgs.callPackage ./openmono-nerd.nix { }) ];
  fonts.fontconfig.enable = lib.mkIf (!darwin) true;

  # Keep the native path on macOS so Home Manager replaces its previous link.
  home.file."Library/Application Support/com.mitchellh.ghostty/config.ghostty" = lib.mkIf darwin {
    source = format.generate "ghostty-config" settings;
    force = true;
  };
  programs.ghostty = lib.mkIf (!darwin) {
    enable = true;
    inherit settings;
  };
  xdg.configFile = lib.mkIf (!darwin) { "ghostty/config".force = true; };
}
