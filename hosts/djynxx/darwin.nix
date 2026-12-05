{ lib, ... }:
{
  imports = [ ../../config/keyboard ../../config/nvim/darwin.nix ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  networking = {
    hostName = "djynxx";
    computerName = "djynxx";
    localHostName = "djynxx";
  };
  nixpkgs.config.allowUnfreePredicate = pkg: lib.getName pkg == "bartender";

  # Determinate manages Nix, its daemon, and /etc/nix/nix.conf.
  nix.enable = false;

  system.stateVersion = 6;
  system.primaryUser = "nick";
  users.users.nick.home = "/Users/nick";

  homebrew = {
    enable = true;
    taps = [ "sozercan/repo" "stablyai/orca" ];
    casks = [
      "azure-cli"
      "codexbar"
      "discord"
      "ghostty"
      "sozercan/repo/kaset"
      "muesli"
      "stablyai/orca/orca"
      "raycast"
    ];
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.nick = import ./home.nix;
  };
}
