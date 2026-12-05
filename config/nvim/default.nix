{ config, lib, pkgs, ... }:
let
  darwin = pkgs.stdenv.hostPlatform.isDarwin;
  bootstrap = ''
    require("config.lazy")
  '';
in
{
  # The Darwin system module owns installation on the Mac. On Linux the
  # native Home Manager module owns both the package and generated init.lua.
  programs.neovim = lib.mkIf (!darwin) {
    enable = true;
    initLua = bootstrap;
  };

  # The wrapper copies this desktop entry and changes only its display name.
  # Prefer the original entry; its Exec still resolves the wrapped nvim from PATH.
  xdg.dataFile."applications/nvim.desktop" = lib.mkIf (!darwin) {
    source = "${config.programs.neovim.package}/share/applications/nvim.desktop";
    force = true;
  };

  xdg.configFile = {
    "nvim/init.lua" = { force = true; } // lib.optionalAttrs darwin { text = bootstrap; };
    "nvim/lua" = {
      source = ./lua;
      recursive = true;
      force = true;
    };
    "nvim/spell/es.utf-8.spl" = {
      source = pkgs.fetchurl {
        url = "https://ftp.nluug.nl/pub/vim/runtime/spell/es.utf-8.spl";
        hash = "sha256-ljY3rJJc+KUb8gf6w5LWtMaXlXEdzC1ICbeIRq42e+M=";
      };
      force = true;
    };
    "nvim/spell/ru.utf-8.spl" = {
      source = pkgs.fetchurl {
        url = "https://ftp.nluug.nl/pub/vim/runtime/spell/ru.utf-8.spl";
        hash = "sha256-6y0714ogILMLzAp8/r2s6/t6QnWBEU9muIpXeubaxU0=";
      };
      force = true;
    };
  };
}
