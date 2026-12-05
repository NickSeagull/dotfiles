{ pkgs, darwin, linux }:
let
  lib = pkgs.lib;
  mac = darwin.home-manager.users.nick;
  tower = linux.home-manager.users.nick;
  configPaths = [ "nvim/init.lua" "nvim/lua" "nvim/spell/es.utf-8.spl" "nvim/spell/ru.utf-8.spl" ];
  managedOn = home: builtins.all (path: home.xdg.configFile.${path}.force or false) configPaths;
  bootsLazyVim = home: lib.hasInfix ''require("config.lazy")'' home.xdg.configFile."nvim/init.lua".text;
  brewNeovims = builtins.filter (brew: brew.name == "neovim") darwin.homebrew.brews;
  check = condition: message: if condition then true else throw "Neovim ownership: ${message}";
in
assert check (managedOn mac && managedOn tower) "both hosts must force-link the bootstrap, Lua directory and two dictionaries";
assert check (bootsLazyVim mac && bootsLazyVim tower) "both generated startup files must load LazyVim";
assert check (mac.xdg.configFile."nvim/lua".source == tower.xdg.configFile."nvim/lua".source)
  "both hosts must use the same Lua source";
assert check (builtins.length brewNeovims == 1 && !mac.programs.neovim.enable && tower.programs.neovim.enable)
  "the Mac uses Homebrew and the tower uses the Home Manager Neovim module";
pkgs.runCommand "neovim-ownership" { } "touch $out"
