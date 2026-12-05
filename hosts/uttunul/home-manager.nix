{
  home-manager = {
    useGlobalPkgs = true;
    # Keep home-manager-path in ~/.nix-profile for the running GNOME session.
    useUserPackages = false;
    users.nick = import ./home.nix;
  };
}
