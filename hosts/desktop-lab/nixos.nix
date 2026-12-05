{ config, lib, pkgs, ... }:
let
  portalPackages = [ pkgs.xdg-desktop-portal ] ++ config.home-manager.users.lab.xdg.portal.extraPortals;
in
{
  boot.loader.systemd-boot = {
    enable = true;
    editor = false;
  };
  boot.kernelParams = [ "console=tty0" "console=ttyAMA0,115200" ];
  boot.initrd.availableKernelModules = [ "virtio_pci" "virtio_blk" "virtio_scsi" "xhci_pci" "usbhid" ];
  fileSystems."/" = {
    device = "/dev/disk/by-label/lab-root";
    fsType = "ext4";
  };
  fileSystems."/boot" = {
    device = "/dev/disk/by-label/lab-efi";
    fsType = "vfat";
    options = [ "umask=0077" ];
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  networking.hostName = "desktop-lab";
  networking.networkmanager.enable = true;
  services.qemuGuest.enable = true;
  services.openssh = {
    enable = true;
    # Use standard runtime authorized_keys files; no keys are managed here.
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
  };
  hardware.graphics.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };
  services.dbus.enable = true;
  # Register the same backends with D-Bus/systemd; HM remains the portal config owner.
  services.dbus.packages = portalPackages;
  systemd.packages = portalPackages;
  environment.pathsToLink = [ "/share/applications" "/share/xdg-desktop-portal" ];
  security.polkit.enable = true;
  security.rtkit.enable = true;
  security.pam.services.hyprlock = { };

  programs.dconf.enable = true;
  programs.zsh.enable = true;
  users.mutableUsers = true;
  users.users.lab = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [ "networkmanager" "wheel" ];
  };

  # Greetd uses the login PAM stack to register the VT seat with logind.
  # Home Manager owns the compositor and its Hyprland portal.
  services.greetd = {
    enable = true;
    settings = let
      session = {
        user = "lab";
        command = lib.getExe' config.home-manager.users.lab.wayland.windowManager.hyprland.finalPackage "start-hyprland";
      };
    in {
      initial_session = session;
      default_session = {
        user = "greeter";
        command = lib.getExe pkgs.tuigreet + " --cmd " + lib.escapeShellArg session.command;
      };
    };
  };

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.users.lab = {
    imports = [
      ../../config/desktop-input/preview-home.nix
      ../../config/ghostty
      ../../config/herdr
      ../../config/nvim
      ../../config/shell
    ];
    programs.fd.enable = true;
    programs.firefox.enable = true;
    programs.git.enable = true;
    programs.ripgrep.enable = true;
    xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    home.packages = [ pkgs.nautilus ];
    home.stateVersion = "26.05";
  };

  system.stateVersion = "26.05";
}
