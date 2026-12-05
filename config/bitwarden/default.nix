{ pkgs, ... }:
{
  # The desktop app owns its mutable vault, sign-in state, and appearance.
  home.packages = [ pkgs.bitwarden-desktop ];
}
