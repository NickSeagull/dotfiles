{ config, lib, pkgs, ... }:
let
  hyprctl = "${config.wayland.windowManager.hyprland.package}/bin/hyprctl";
  apps = pkgs.writeShellScriptBin "workstation-apps" ''
    if ! reply="$(${hyprctl} eval 'hl.dispatch(hl.dsp.submap("reset"))' 2>/dev/null)" || [ "$reply" != ok ]; then
      printf '%s\n' 'No se pudo volver al modo de escritura en Hyprland.' >&2
      exit 1
    fi
    # Keep XDG precedence for inherited paths and fill in missing Nix profiles.
    add_data_dir() {
      case ":''${XDG_DATA_DIRS:-}:" in
        *":$1:"*) ;;
        *) XDG_DATA_DIRS="$1''${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}" ;;
      esac
    }
    add_data_dir /run/current-system/sw/share
    add_data_dir ${lib.escapeShellArg "${config.home.profileDirectory}/share"}
    export XDG_DATA_DIRS
    export XDG_CURRENT_DESKTOP="''${XDG_CURRENT_DESKTOP:-Hyprland}"
    exec ${lib.getExe config.programs.fuzzel.package}
  '';
  herdr = pkgs.writeShellScriptBin "workstation-herdr" ''
    if ! reply="$(${hyprctl} eval 'workstation_show_herdr()' 2>/dev/null)" || [ "$reply" != ok ]; then
      printf '%s\n' 'No se pudo mostrar Herdr en Hyprland.' >&2
      exit 1
    fi
  '';
  herdrEntry = pkgs.makeDesktopItem {
    name = "workstation-herdr";
    desktopName = "Herdr";
    comment = "Mostrar el espacio de trabajo de Herdr";
    exec = lib.getExe herdr;
    icon = "utilities-terminal";
    categories = [ "Utility" ];
    notShowIn = [ "GNOME" ];
  };
in
lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        terminal = "${lib.getExe config.programs.ghostty.package} -e {cmd}";
        font = "OpenMono Nerd:size=16";
        prompt = ''""'';
        placeholder = "Buscar aplicaciones";
        lines = 12;
        # Legacy supplies the full-color XDG action icons; it inherits hicolor.
        icon-theme = "AdwaitaLegacy";
        filter-desktop = "yes";
        list-executables-in-path = "no";
        horizontal-pad = 16;
        vertical-pad = 12;
        inner-pad = 8;
      };
      colors = {
        background = "2d2b55ff";
        text = "ffffffff";
        prompt = "fad000ff";
        placeholder = "a599e9ff";
        input = "ffffffff";
        match = "fad000ff";
        selection = "b362ffff";
        selection-text = "1e1e3fff";
        selection-match = "1e1e3fff";
        border = "fad000ff";
      };
      border = {
        width = 2;
        radius = 8;
      };
      key-bindings.execute-input = "none";
    };
  };

  xdg.configFile."fuzzel/fuzzel.ini".force = true;
  home.packages = [ apps herdr pkgs.adwaita-icon-theme-legacy pkgs.hicolor-icon-theme ];
  xdg.dataFile."applications/workstation-herdr.desktop" = {
    source = "${herdrEntry}/share/applications/workstation-herdr.desktop";
    force = true;
  };
}
