{
  description = "Workstation configurations for djynxx and uttunul";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Match the installed tower's NixOS and driver ABI.
    nixpkgs-tower.url = "github:NixOS/nixpkgs/dd3cfcafd3168dacca0c76edcb40f60247041ade";
    home-manager-tower.url = "github:nix-community/home-manager/release-26.11";
    home-manager-tower.inputs.nixpkgs.follows = "nixpkgs-tower";

  };

  outputs = { self, nix-darwin, home-manager, nixpkgs-tower, home-manager-tower, ... }: rec {
    darwinConfigurations.djynxx = nix-darwin.lib.darwinSystem {
      modules = [
        ./hosts/djynxx/darwin.nix
        home-manager.darwinModules.home-manager
      ];
    };

    nixosConfigurations.uttunul = nixpkgs-tower.lib.nixosSystem {
      specialArgs.dotfilesSource = self.outPath;
      modules = [
        ./hosts/uttunul/nixos.nix
        home-manager-tower.nixosModules.home-manager
      ];
    };

    nixosModules.hyprland-companion = import ./config/desktop-input/nixos-companion.nix;

    nixosConfigurations.desktop-lab = nixpkgs-tower.lib.nixosSystem {
      system = "aarch64-linux";
      modules = [
        ./hosts/desktop-lab/nixos.nix
        home-manager-tower.nixosModules.home-manager
      ];
    };

    packages.aarch64-darwin = {
      desktop-vm-tools = darwinConfigurations.djynxx.pkgs.qemu;
      desktop-lab = darwinConfigurations.djynxx.pkgs.callPackage ./config/desktop-vm { };
    };
    apps.aarch64-darwin.desktop-lab = {
      type = "app";
      program = "${packages.aarch64-darwin.desktop-lab}/bin/desktop-lab";
    };

    checks.x86_64-linux.uttunul-system = import ./hosts/uttunul/system-check.nix {
      inherit (nixosConfigurations.uttunul) pkgs;
      tower = nixosConfigurations.uttunul.config;
      mac = darwinConfigurations.djynxx.config.home-manager.users.nick;
      expectedKernel = nixosConfigurations.uttunul.pkgs.linuxPackages.kernel;
    };

    checks.aarch64-darwin = {
      neovim-ownership = import ./config/nvim/tests/ownership.nix {
        inherit (darwinConfigurations.djynxx) pkgs;
        darwin = darwinConfigurations.djynxx.config;
        linux = nixosConfigurations.uttunul.config;
      };
      workstation-desktop = import ./config/desktop-validation/check.nix {
        inherit (darwinConfigurations.djynxx) pkgs;
        tower = nixosConfigurations.uttunul.config.home-manager.users.nick;
        mac = darwinConfigurations.djynxx.config.home-manager.users.nick;
      };
      desktop-lab = import ./config/desktop-validation/check.nix {
        inherit (darwinConfigurations.djynxx) pkgs;
        tower = nixosConfigurations.desktop-lab.config.home-manager.users.lab;
        mac = darwinConfigurations.djynxx.config.home-manager.users.nick;
      };
      uttunul-apps = import ./hosts/uttunul/apps-check.nix {
        inherit (darwinConfigurations.djynxx) pkgs;
        tower = nixosConfigurations.uttunul.config.home-manager.users.nick;
        mac = darwinConfigurations.djynxx.config.home-manager.users.nick;
      };
    };
  };
}
