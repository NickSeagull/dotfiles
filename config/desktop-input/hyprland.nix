{ intent, deferred, showHerdr ? null, openLauncher ? null }:
let
  lua = builtins.toJSON;
  setMode = mode: "hl.dsp.submap(${lua (if mode == "typing" then "reset" else mode)})";
  returnToDesktop = command: ''function() hl.dispatch(${setMode "desktop"}); hl.dispatch(${command}) end'';
  dir = d: lua (builtins.substring 0 1 d);
  # XKB keycodes (evdev + 8) so letters and workspace digits do not change with the alphabet.
  keys = {
    enter = "Return"; escape = "Escape"; space = "space"; tab = "Tab"; f10 = "F10";
    h = "code:43"; j = "code:44"; k = "code:45"; l = "code:46";
    t = "code:28"; f = "code:41"; q = "code:24"; r = "code:27";
    w = "code:25"; m = "code:58"; s = "code:39";
  } // builtins.listToAttrs (map (n: {
    name = toString (if n == 10 then 0 else n);
    value = "code:${toString (n + 9)}";
  }) intent.workspaces);
  mods = { alt = "ALT"; shift = "SHIFT"; };
  compiled = import ./compile-bindings.nix {
    inherit intent;
    deferred = builtins.removeAttrs deferred (if openLauncher == null then [ ] else [ "openLauncher" ]);
    keyName = binding: builtins.concatStringsSep " + " (map (m: mods.${m}) binding.mods ++ [ keys.${binding.key} ]);
    actions = {
      setMode = setMode;
      escapeDesktop = _: setMode "typing";
      toggleFloat = _: ''hl.dsp.window.float({ action = "toggle" })'';
      maximize = _: ''hl.dsp.window.fullscreen({ mode = "maximized" })'';
      fullscreen = _: ''hl.dsp.window.fullscreen({ mode = "fullscreen" })'';
      closeWindow = _: "hl.dsp.window.close()";
      previousWorkspace = _: ''hl.dsp.focus({ workspace = "previous" })'';
      focusWindow = d: "hl.dsp.focus({ direction = ${dir d} })";
      moveWindow = d: "hl.dsp.window.move({ direction = ${dir d} })";
      focusWorkspace = n: "hl.dsp.focus({ workspace = ${lua n} })";
      resizeWindow = { axis, delta }: "hl.dsp.window.resize({ relative = true, x = ${toString (if axis == "width" then delta else 0)}, y = ${toString (if axis == "height" then delta else 0)} })";
      transferWindow = { workspace ? null, monitor ? null, follow }:
        returnToDesktop "hl.dsp.window.move({ ${if workspace != null then "workspace = ${lua workspace}" else "monitor = ${dir monitor}"}, follow = ${lua follow} })";
      focusMonitor = d: returnToDesktop "hl.dsp.focus({ monitor = ${dir d} })";
      transferWorkspace = d: returnToDesktop "hl.dsp.workspace.move({ monitor = ${dir d} })";
    } // (if showHerdr == null then { } else {
      showHerdr = _: "workstation_show_herdr";
    }) // (if openLauncher == null then { } else {
      openLauncher = _: ''function() hl.dispatch(${setMode "typing"}); hl.exec_cmd(${lua openLauncher.command}) end'';
    });
  };
  bindings = mode: builtins.concatStringsSep "\n" (map (b:
    "hl.bind(${lua b.key}, ${b.command}${if b.action == "resizeWindow" then ", { repeating = true }" else ""})"
  ) compiled.byMode.${mode});
in
{
  inherit (compiled) deferred;
  lua = (if showHerdr == null then "" else ''
    local launch_not_before = 0
    function workstation_show_herdr()
      hl.dispatch(${setMode "typing"})
      for _, window in ipairs(hl.get_windows({ class = ${lua showHerdr.appId} })) do
        if window.mapped then
          hl.dispatch(hl.dsp.focus({ window = "address:" .. window.address }))
          return
        end
      end
      local now = os.time()
      if now >= launch_not_before then
        launch_not_before = now + 3
        hl.exec_cmd(${lua showHerdr.command})
      end
    end
  '') + ''
    hl.config({ input = { follow_mouse = 0 } })
    ${bindings "typing"}
    ${builtins.concatStringsSep "\n" (map (mode: ''
      hl.define_submap(${lua mode}, function()
        ${bindings mode}
        hl.bind("catchall", hl.dsp.no_op(), { ignore_mods = true })
      end)
    '') intent.modal)}
  '';
}
