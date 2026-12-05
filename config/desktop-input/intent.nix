let
  modal = [ "desktop" "resize" "move" "send" "monitor" "workspace" ];
  modes = [ "typing" ] ++ modal;
  directions = { h = "left"; j = "down"; k = "up"; l = "right"; };
  workspaces = builtins.genList (i: i + 1) 10;
  bind = mode: mods: key: action: arg: { inherit mode mods key action arg; };
  key = mode: bind mode [ ];
  desktop = key "desktop";
  directionKeys = mode: mods: action: arg:
    builtins.map (k: bind mode mods k action (arg directions.${k})) (builtins.attrNames directions);
  numberKeys = mode: action: arg:
    builtins.map (n: key mode (toString (if n == 10 then 0 else n)) action (arg n)) workspaces;
  eachMode = mods: k: action: builtins.map (mode: bind mode mods k action null) modes;
  transfer = mode: follow:
    numberKeys mode "transferWindow" (n: { workspace = n; inherit follow; })
    ++ directionKeys mode [ ] "transferWindow" (direction: { monitor = direction; inherit follow; });
in
{
  inherit modes modal workspaces;
  bindings = [
    (bind "typing" [ "alt" ] "enter" "setMode" "desktop")
    (desktop "t" "toggleFloat" null)
    (desktop "f" "maximize" null)
    (bind "desktop" [ "shift" ] "f" "fullscreen" null)
    (desktop "q" "closeWindow" null)
    (desktop "tab" "previousWorkspace" null)
    (desktop "r" "setMode" "resize")
    (desktop "w" "setMode" "move")
    (bind "desktop" [ "shift" ] "w" "setMode" "send")
    (desktop "m" "setMode" "monitor")
    (desktop "s" "setMode" "workspace")
    (key "resize" "enter" "setMode" "desktop")
  ]
  ++ eachMode [ "alt" ] "space" "openLauncher"
  ++ eachMode [ "alt" "shift" ] "space" "showHerdr"
  ++ eachMode [ "alt" ] "f10" "toggleDictation"
  ++ eachMode [ "alt" "shift" ] "escape" "escapeDesktop"
  ++ builtins.map (mode: key mode "escape" "setMode" "typing") modal
  ++ directionKeys "desktop" [ ] "focusWindow" (d: d)
  ++ directionKeys "desktop" [ "shift" ] "moveWindow" (d: d)
  ++ numberKeys "desktop" "focusWorkspace" (n: n)
  ++ directionKeys "resize" [ ] "resizeWindow" (d: {
    axis = if d == "left" || d == "right" then "width" else "height";
    delta = if d == "left" || d == "up" then -40 else 40;
  })
  ++ transfer "move" true ++ transfer "send" false
  ++ directionKeys "monitor" [ ] "focusMonitor" (d: d)
  ++ directionKeys "workspace" [ ] "transferWorkspace" (d: d);

  inputRecovery = { owner = "kanata"; physicalKeys = [ "lctl" "spc" "esc" ]; };
}
