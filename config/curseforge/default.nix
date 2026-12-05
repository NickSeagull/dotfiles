{ pkgs, ... }:
let
  curseforge = pkgs.callPackage ./package.nix { };
in
{
  home.packages = [ curseforge ];
  # GNOME can discover the desktop entry in an existing login without waiting
  # for shell profile changes or requiring a system-level package.
  xdg.dataFile."applications/curseforge.desktop" = {
    source = "${curseforge}/share/applications/curseforge.desktop";
    force = true;
  };
}
