# Evaluate with the same arguments as apps-check.nix; no profile is activated.
{ pkgs, tower, mac }:
let
  interface = "org/gnome/desktop/interface";
  passes = overrides: (builtins.tryEval ((import ./apps-check.nix {
    inherit pkgs mac;
    tower = tower // overrides;
  }).drvPath)).success;
  passesDconf = settings: passes { dconf = tower.dconf // { inherit settings; }; };
  passesServices = overrides: passes {
    systemd = tower.systemd // {
      user = tower.systemd.user // { services = tower.systemd.user.services // overrides; };
    };
  };
  agentUnit = target: {
    Unit = { After = [ target ]; PartOf = [ target ]; };
    Install.WantedBy = [ target ];
  };
in
assert passes { };
assert passesDconf { ${interface} = { }; };
assert passesDconf { ${interface}.color-scheme = "prefer-dark"; };
assert !passesDconf { ${interface}.color-scheme = "prefer-light"; };
assert !passesDconf { ${interface} = { color-scheme = "prefer-dark"; gtk-theme = "Adwaita"; }; };
assert !passesDconf { ${interface}.color-scheme = "prefer-dark"; "org/gnome/desktop/wm/preferences".focus-mode = "mouse"; };
assert !passesServices { "org.gnome.Shell@wayland" = agentUnit "hyprland-session.target"; };
assert !passesServices { polkit-gnome = agentUnit "graphical-session.target"; };
assert !passesServices {
  polkit-gnome = (agentUnit "hyprland-session.target") // {
    Install.WantedBy = [ "hyprland-session.target" "graphical-session.target" ];
  };
};
true
