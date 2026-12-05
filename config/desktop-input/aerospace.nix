{ intent, deferred }:
let
  setMode = mode: "mode ${if mode == "typing" then "main" else mode}";
  keyNames = { escape = "esc"; };
  compiled = import ./compile-bindings.nix {
    inherit intent deferred;
    keyName = { mods, key, ... }: builtins.concatStringsSep "-" (mods ++ [ (keyNames.${key} or key) ]);
    actions = {
      setMode = setMode;
      escapeDesktop = _: "enable off";
      toggleFloat = _: "layout floating tiling";
      maximize = _: "fullscreen";
      fullscreen = _: "macos-native-fullscreen";
      closeWindow = _: "close";
      previousWorkspace = _: "workspace-back-and-forth";
      focusWindow = d: "focus ${d}";
      moveWindow = d: "move ${d}";
      focusWorkspace = n: "workspace ${toString n}";
      resizeWindow = { axis, delta }: "resize ${axis} ${if delta > 0 then "+" else ""}${toString delta}";
      transferWindow = { workspace ? null, monitor ? null, follow }:
        let flag = if follow then " --focus-follows-window" else "";
        in [ (setMode "desktop") (if workspace != null then
          "move-node-to-workspace${flag} ${toString workspace}"
        else "move-node-to-monitor${flag} ${monitor}") ];
      focusMonitor = d: [ (setMode "desktop") "focus-monitor ${d}" ];
      transferWorkspace = d: [ (setMode "desktop") "move-workspace-to-monitor ${d}" ];
    };
  };
in
{
  inherit (compiled) deferred;
  # There is no wildcard HotKey in the pinned AeroSpace. Do not elide this gate.
  limits = { unassignedModalKeys = "AeroSpace registers only enumerated hotkeys; unregistered keys can reach the app."; };
  settings = {
    default-root-container-layout = "tiles";
    persistent-workspaces = map toString intent.workspaces;
    key-mapping.preset = "qwerty";
    on-focused-monitor-changed = [ ];
    mode = builtins.listToAttrs (map (mode: {
      name = if mode == "typing" then "main" else mode;
      value.binding = builtins.listToAttrs (map (binding: {
        name = binding.key;
        value = binding.command;
      }) compiled.byMode.${mode});
    }) intent.modes);
  };
}
