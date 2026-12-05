{ hmPath, nixpkgsPath }:
let
  mkHome = system: imports:
    import (hmPath + "/modules") {
      pkgs = import nixpkgsPath {
        inherit system;
        overlays = [ (_: prev: {
          makeDesktopItem = args:
            assert args.name != "workstation-herdr" || (
              args.notShowIn == [ "GNOME" ]
              && (args.onlyShowIn or [ ]) == [ ]
              && !((args.extraConfig or { }) ? OnlyShowIn)
            );
            prev.makeDesktopItem args;
        }) ];
      };
      configuration = {
        inherit imports;
        home = {
          username = "fixture";
          homeDirectory = "/home/fixture";
          stateVersion = "26.05";
        };
      };
    };
  linux = (mkHome "x86_64-linux" [ ./default.nix ../ghostty ../nvim ]).config;
  mac = (mkHome "aarch64-darwin" [ ./default.nix ../ghostty ../nvim ]).config;
  lib = import (nixpkgsPath + "/lib");
  inherit (linux.programs.fuzzel) settings;
  wrapper = name: builtins.head (builtins.filter (p: p.name == name) linux.home.packages);
  entryPath = "applications/workstation-herdr.desktop";
  entry = linux.xdg.dataFile.${entryPath};
  wrapperNames = [ "workstation-apps" "workstation-herdr" ];
  packages = config: map lib.getName config.home.packages;
  iconPackages = [ "adwaita-icon-theme-legacy" "hicolor-icon-theme" ];
  neovimEntry = "applications/nvim.desktop";
in
assert linux.programs.fuzzel.enable;
assert linux.xdg.configFile."fuzzel/fuzzel.ini".force;
assert settings.main.filter-desktop == "yes";
assert settings.main.prompt == ''""'';
assert settings.colors.prompt == "fad000ff";
assert settings.main.lines == 12;
assert settings.main.font == "OpenMono Nerd:size=16";
assert settings.main.icon-theme == "AdwaitaLegacy";
assert builtins.all (name: builtins.elem name (packages linux)) iconPackages;
assert builtins.all (name: !(builtins.elem name (packages mac))) iconPackages;
assert linux.home.file."${linux.xdg.dataHome}/${neovimEntry}".force;
assert toString linux.xdg.dataFile.${neovimEntry}.source == "${linux.programs.neovim.package}/share/${neovimEntry}";
assert builtins.elem linux.programs.neovim.finalPackage linux.home.packages;
assert !(mac.xdg.dataFile ? ${neovimEntry});
assert settings.main.list-executables-in-path == "no";
assert settings.key-bindings.execute-input == "none";
assert settings.main.terminal == "${lib.getExe linux.programs.ghostty.package} -e {cmd}";
assert lib.hasInfix ''hl.dispatch(hl.dsp.submap("reset"))'' (wrapper "workstation-apps").text;
assert lib.hasInfix "${linux.home.profileDirectory}/share" (wrapper "workstation-apps").text;
assert lib.hasInfix "workstation_show_herdr()" (wrapper "workstation-herdr").text;
assert linux.home.file."${linux.xdg.dataHome}/${entryPath}".force;
assert lib.hasSuffix "/share/${entryPath}" (toString entry.source);
assert linux.programs.ghostty.settings.command == [ "direct:${lib.getExe linux.programs.zsh.package} -l" ];
assert !mac.programs.ghostty.enable;
assert !mac.programs.fuzzel.enable;
assert !(mac.xdg.dataFile ? ${entryPath});
assert builtins.all (p: !(builtins.elem (p.name or "") wrapperNames)) mac.home.packages;
assert mac.home.file."Library/Application Support/com.mitchellh.ghostty/config.ghostty".force;
{
  apps = (wrapper "workstation-apps").text;
  herdr = (wrapper "workstation-herdr").text;
  hyprctl = "${linux.wayland.windowManager.hyprland.package}/bin/hyprctl";
  fuzzel = lib.getExe linux.programs.fuzzel.package;
  profileShare = "${linux.home.profileDirectory}/share";
}
