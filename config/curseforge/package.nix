{ appimageTools, fetchurl, lib, makeDesktopItem }:
let
  pname = "curseforge";
  version = "1.328.0-43478";
  src = fetchurl {
    url = "https://curseforge.overwolf.com/downloads/curseforge-latest-linux.AppImage";
    hash = "sha256-OSG5vHmY654luaHC+0gKb0Bdjxnn012z+rGqX5MX40w=";
  };
  contents = appimageTools.extractType2 { inherit pname version src; };
  desktop = makeDesktopItem {
    name = pname;
    desktopName = "CurseForge";
    exec = pname;
    icon = pname;
    categories = [ "Game" ];
  };
in
appimageTools.wrapType2 {
  inherit pname version src;
  extraInstallCommands = ''
    install -Dm644 ${contents}/.DirIcon "$out/share/pixmaps/curseforge.png"
    install -Dm644 ${desktop}/share/applications/curseforge.desktop "$out/share/applications/curseforge.desktop"
    substituteInPlace "$out/share/applications/curseforge.desktop" \
      --replace-fail 'Exec=curseforge' "Exec=$out/bin/curseforge" \
      --replace-fail 'Icon=curseforge' "Icon=$out/share/pixmaps/curseforge.png"
  '';
  meta = {
    description = "CurseForge desktop app for managing game mods";
    homepage = "https://www.curseforge.com/download/app";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = "curseforge";
  };
}
