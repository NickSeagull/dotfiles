{ config, lib, osConfig, pkgs, ... }:
let
  # Use the Azure CLI already managed by nix-darwin's Homebrew configuration.
  # Git appends the operation argument; the helper must end at `f`, without a newline.
  azureCredentialHelper = lib.removeSuffix "\n" ''
    !f() {
      test "$1" = get || return 0
      bearer=
      while IFS= read -r line && test -n "$line"; do
        case "$line" in 'capability[]=authtype') bearer=1 ;; esac
      done
      token=$(${lib.escapeShellArg "${osConfig.homebrew.prefix}/bin/az"} account get-access-token --resource 499b84ac-1321-427f-aa17-267ca6975798 --query accessToken --output tsv --only-show-errors) || return $?
      test -n "$token" || return 1
      if test "$bearer" = 1; then
        printf 'capability[]=authtype\nauthtype=Bearer\ncredential=%s\n' "$token"
      else
        printf 'username=azure-cli\npassword=%s\n' "$token"
      fi
    }; f
  '';
in
{
  imports = [
    ../../config/agent-skills
    ../../config/codex
    ../../config/development
    ../../config/ghostty
    ../../config/herdr
    ../../config/nvim
    ../../config/orca
    ../../config/shell
    ../../config/wallpaper.nix
  ];

  home.username = "nick";
  home.homeDirectory = "/Users/nick";
  home.stateVersion = "26.05";

  programs.zsh = {
    # The local .zprofile runs brew shellenv before .zshrc. Use the same
    # direnv as the hook without moving the whole Nix profile ahead of Brew.
    initContent = let
      direnvBin = dirOf (lib.getExe config.programs.direnv.package);
    in ''
      path=("${direnvBin}" "''${(@)path:#${direnvBin}}")
    '';
    envExtra = ''
      export PATH="/Applications/Docker.app/Contents/Resources/bin:$PATH"
    '';
    completionInit = ''
      fpath=("$HOME/.docker/completions" $fpath)
      autoload -Uz compinit
      compinit
    '';
  };

  home.packages = [
    # Bartender 6 supports macOS 26; nixpkgs' older download URL returns 404.
    (pkgs.bartender.overrideAttrs (finalAttrs: _: {
      version = "6.6.2";
      src = pkgs.fetchzip {
        url = "https://downloads.macbartender.com/B2/updates/${
          builtins.replaceStrings [ "." ] [ "-" ] finalAttrs.version
        }/Bartender%206.zip";
        hash = "sha256-anIvq/M0/LcnRfVcOq0F7LWx5NSNVyqjfpWfmC/XmkY=";
      };
    }))
  ];
  home.file = {
    ".local/bin/egregorectl" = {
      source = pkgs.writeShellScript "egregorectl" ''
        exec ${pkgs.python3}/bin/python3 ${lib.escapeShellArg "${config.home.homeDirectory}/egregoreOS/bin/egregorectl"} "$@"
      '';
      force = true;
    };
    ".codex/skills/activate-darwin" = {
      source = ../../skills/activate-darwin;
      recursive = true;
      force = true;
    };
    ".codex/skills/configure-lazyvim" = {
      source = ../../skills/configure-lazyvim;
      recursive = true;
      force = true;
    };
    ".codex/skills/configure-app-theme" = {
      source = ../../skills/configure-app-theme;
      recursive = true;
      force = true;
    };
  };

  programs.git.settings.credential = lib.genAttrs [ "https://dev.azure.com" "https://*.visualstudio.com" ] (_: {
    # Reset inherited helpers so Azure tokens never enter another helper's store.
    helper = [ "" azureCredentialHelper ];
    useHttpPath = true;
  });

}
