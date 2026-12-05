{ pkgs, ... }:
{
  # The editor's project tools use this runtime; project environments can override it.
  home.packages = [ pkgs.nodejs ];
  programs = {
    fd.enable = true;
    ripgrep.enable = true;
    lazygit.enable = true;
    gh = {
      enable = true;
      gitCredentialHelper.enable = true;
    };
    git = {
      enable = true;
      settings.user = {
        name = "Nick Seagull";
        email = "github@nickseagull.dev";
      };
    };
  };
  xdg.configFile."git/config".force = true;
}
