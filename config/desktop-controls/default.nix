{ pkgs, lib, ... }:
let
  help = pkgs.writeShellScriptBin "workstation-desktop-help" ''
    exec ${lib.getExe pkgs.zenity} --text-info --filename=${./shortcuts.txt} \
      --title='Atajos del escritorio' --width=680 --height=580 --ok-label=Cerrar
  '';
  desktopEntry = pkgs.makeDesktopItem {
    name = "workstation-desktop-help";
    desktopName = "Atajos del escritorio";
    comment = "Consultar los controles de ventanas y escritorios";
    exec = lib.getExe help;
    icon = "help-browser";
    categories = [ "Utility" ];
    notShowIn = [ "GNOME" ];
  };
in
{
  home.packages = [ help ];
  xdg.dataFile."applications/workstation-desktop-help.desktop" = {
    source = "${desktopEntry}/share/applications/workstation-desktop-help.desktop";
    force = true;
  };
}
