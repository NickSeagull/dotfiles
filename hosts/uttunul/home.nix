{
  imports = [
    ../../config/bitwarden
    ../../config/curseforge
    ../../config/desktop-input/preview-home.nix
    ../../config/development
    ../../config/ghostty
    ../../config/herdr
    ../../config/nvim
    ../../config/shell
    ../../config/vesktop
  ];

  home = {
    username = "nick";
    homeDirectory = "/home/nick";
    stateVersion = "26.05";
  };
}
