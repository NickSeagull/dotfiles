{ pkgs, ... }:
let
  privateStateDir = "/var/lib/dotfiles";
  lanSshRuleFile = "${privateStateDir}/ssh-lan.nft";
  lanSshRuleFixture = pkgs.writeText "ssh-lan-check.nft" ''
    ip saddr 192.0.2.1 tcp dport 22 accept
  '';
in
{
  networking.networkmanager.enable = true;
  networking.firewall = {
    enable = true;
    # Install the exact existing rule here as root:root 0600 before switching.
    extraInputRules = ''
      include "${lanSshRuleFile}"
    '';
  };
  networking.nftables = {
    enable = true;
    # Only the sandbox copy uses the fixture. The exact runtime include is
    # mandatory, so nft rejects a missing or invalid rule before applying it.
    preCheckRuleset = ''
      sed -i 's|include "${lanSshRuleFile}"|include "${lanSshRuleFixture}"|' ruleset.conf
    '';
  };

  systemd.tmpfiles.rules = [
    "d ${privateStateDir} 0700 root root -"
    # Adjust the existing file; the private rule must be provisioned separately.
    "z ${lanSshRuleFile} 0600 root root -"
  ];

  services.openssh = {
    enable = true;
    openFirewall = false;
    settings = {
      PasswordAuthentication = true;
      PermitRootLogin = "no";
    };
  };
}
