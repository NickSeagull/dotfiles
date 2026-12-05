# Evaluate this module in isolation with the pinned nixpkgs-tower flake input.
{ nixpkgs }:
let
  inherit (nixpkgs) lib;
  inherit ((lib.nixosSystem {
    modules = [
      ./access.nix
      {
        nixpkgs.hostPlatform = "x86_64-linux";
        system.stateVersion = "26.11";
      }
    ];
  })) config;
  inherit (config.networking) firewall nftables;
  inherit (config.services) openssh;
  runtimeInclude = ''include "/var/lib/dotfiles/ssh-lan.nft"'';
  runtimeScript = lib.last config.systemd.services.nftables.serviceConfig.ExecStart;
in
assert config.networking.networkmanager.enable;
assert firewall.enable && firewall.backend == "nftables";
assert nftables.enable && nftables.checkRuleset;
assert openssh.enable && !openssh.openFirewall;
assert openssh.settings.PasswordAuthentication && openssh.settings.PermitRootLogin == "no";
assert !config.services.tailscale.enable;
assert !(builtins.elem 22 firewall.allowedTCPPorts);
assert !(builtins.any (range: range.from <= 22 && 22 <= range.to) firewall.allowedTCPPortRanges);
assert lib.trim firewall.extraInputRules == runtimeInclude;
assert lib.hasInfix runtimeInclude nftables.tables."nixos-fw".content;
assert lib.hasInfix "s|${runtimeInclude}|include \"/nix/store/" nftables.preCheckRuleset;
assert lib.hasInfix runtimeInclude runtimeScript.text;
assert !(lib.hasInfix "ssh-lan-check.nft" runtimeScript.text);
assert lib.hasInfix "ssh-lan-check.nft" runtimeScript.checkPhase;
assert builtins.elem runtimeScript config.systemd.services.nftables.serviceConfig.ExecReload;
assert config.systemd.services.nftables.reloadIfChanged;
assert builtins.filter (lib.hasInfix "/var/lib/dotfiles") config.systemd.tmpfiles.rules == [
  "d /var/lib/dotfiles 0700 root root -"
  "z /var/lib/dotfiles/ssh-lan.nft 0600 root root -"
];
true
