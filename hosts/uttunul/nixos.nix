{ config, pkgs, ... }:
{
  # Candidate architecture. Add measured hardware and an authorized filesystem
  # layout before building a bootable system.
  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "26.05";
  assertions = [
    {
      assertion = config.fileSystems ? "/";
      message = "uttunul: hardware and the authorized root filesystem have not been configured.";
    }
  ];

  networking.hostName = "uttunul";
  users.users.nick = {
    isNormalUser = true;
    shell = pkgs.zsh;
  };
  programs.zsh.enable = true;
  programs.zsh.enableCompletion = false; # Home Manager owns user completion.

  services = {
    tailscale.enable = true;
    openssh = {
      enable = true;
      openFirewall = false;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
        AllowUsers = [ "nick" ];
      };
    };
  };
  # Final access policy. Any LAN bootstrap exception belongs to the authorized
  # installation phase and must be removed after fresh Tailscale SSH works.
  networking.firewall = {
    enable = true;
    interfaces.${config.services.tailscale.interfaceName}.allowedTCPPorts = config.services.openssh.ports;
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.nick = {
      imports = [ ../../config/development ../../config/ghostty ../../config/nvim ../../config/shell ];
      home.stateVersion = "26.05";
    };
  };
}
