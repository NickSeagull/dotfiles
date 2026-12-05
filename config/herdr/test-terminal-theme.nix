# Evaluate with the actual Home Manager profiles; does not launch Herdr.
{ linux, mac }:
let
  original = (builtins.fromTOML (builtins.readFile ./config.toml)).theme;
  linuxTheme = linux.programs.herdr.settings.theme;
  macTheme = (builtins.fromTOML (builtins.readFile mac.xdg.configFile."herdr/config.toml".source)).theme;
in
assert original.name == "terminal" && !original.auto_switch;
assert macTheme == original;
assert linuxTheme == original // {
  custom = (original.custom or { }) // { surface_dim = "reset"; };
};
true
