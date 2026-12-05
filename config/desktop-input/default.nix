let
  intent = import ./intent.nix;
  deferred = {
    openLauncher = "Needs the launcher's show action and return to typing before launch.";
    showHerdr = "Needs a platform show-or-start action that does not create duplicate windows.";
    toggleDictation = "Needs the Hex toggle and an Escape owner scoped to active recording, not a global Escape bind.";
  };
in
{
  inherit intent;
  aerospace = import ./aerospace.nix { inherit intent deferred; };
  hyprland = import ./hyprland.nix { inherit intent deferred; };
  kanata = import ./kanata.nix;
}
