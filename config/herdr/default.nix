{ config, lib, pkgs, ... }:
let
  darwin = pkgs.stdenv.hostPlatform.isDarwin;
  readToml = file: builtins.fromTOML (builtins.readFile file);
  settings = readToml ./config.toml;
  sidebar = (readToml ./sidebar.toml).sidebar;
in
{
  # The Mac keeps its existing Herdr executable. The tower uses the native
  # Home Manager program module from its pinned 26.11 release.
  programs = lib.optionalAttrs (!darwin) {
    herdr = {
      enable = true;
      settings = settings // {
        terminal.default_shell = lib.getExe config.programs.zsh.package;
        # In the terminal theme, focused tabs use surface_dim as foreground.
        theme = settings.theme // {
          custom = (settings.theme.custom or { }) // { surface_dim = "reset"; };
        };
        keys = settings.keys // {
          command = builtins.filter (binding: !lib.hasPrefix "cmd+" binding.key) settings.keys.command;
        };
      };
    };
  };

  xdg.configFile = {
    "herdr/config.toml" = { force = true; } // lib.optionalAttrs darwin { source = ./config.toml; };
    "herdr-nvim/config.toml" = {
      force = true;
      source = if darwin then ./sidebar.toml else (pkgs.formats.toml { }).generate "herdr-nvim.toml" {
        sidebar = sidebar // { nvim_bin = lib.getExe config.programs.neovim.finalPackage; };
      };
    };
  };
}
