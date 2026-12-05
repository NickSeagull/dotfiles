let
  spec = import ./default.nix;
  inherit (spec) intent;
  aero = spec.aerospace.settings.mode;
  hypr = spec.hyprland.lua;
  lines = builtins.filter builtins.isString (builtins.split "\n" hypr);
  count = predicate: values: builtins.length (builtins.filter predicate values);
  luaContains = fragment: builtins.any (line: builtins.replaceStrings [ fragment ] [ "" ] line != line) lines;
  deferredBindings = count (b: builtins.hasAttr b.action spec.aerospace.deferred) intent.bindings;
  aeroCount = builtins.foldl' (sum: mode: sum + builtins.length (builtins.attrNames mode.binding)) 0 (builtins.attrValues aero);
  fixture = { mode = "typing"; key = "escape"; mods = [ "alt" "shift" ]; action = "escapeDesktop"; arg = null; };
  compile = changes: import ./compile-bindings.nix ({
    intent.bindings = [ fixture ];
    keyName = b: builtins.concatStringsSep "-" (b.mods ++ [ b.key ]);
    actions.escapeDesktop = _: "example";
    deferred = { };
  } // changes);
  rejects = expr: !(builtins.tryEval (builtins.deepSeq expr true)).success;
in
assert builtins.length intent.bindings == 104;
assert deferredBindings == 21;
assert aeroCount == 83 && count (line: builtins.match ".*hl\\.bind\\(.*" line != null) lines == 83 + 6;
assert builtins.attrNames spec.aerospace.deferred == [ "openLauncher" "showHerdr" "toggleDictation" ];
assert spec.hyprland.deferred == spec.aerospace.deferred;
assert aero.main.binding == { alt-enter = "mode desktop"; alt-shift-esc = "enable off"; };
assert builtins.all (mode: aero.${mode}.binding.esc == "mode main" && aero.${mode}.binding.alt-shift-esc == "enable off") intent.modal;
assert count (line: builtins.match ".*hl\\.bind\\(\"Escape\", hl\\.dsp\\.submap\\(\"reset\"\\)\\).*" line != null) lines == 6;
assert count (line: builtins.match ".*hl\\.bind\\(\"ALT [\\+] SHIFT [\\+] Escape\".*" line != null) lines == 7;
assert count (line: builtins.match ".*hl\\.bind\\(\"catchall\".*" line != null) lines == 6;
assert aero.desktop.binding."0" == "workspace 10" && luaContains ''"code:19", hl.dsp.focus({ workspace = 10 })'';
assert aero.move.binding.h == [ "mode desktop" "move-node-to-monitor --focus-follows-window left" ];
assert aero.send.binding.h == [ "mode desktop" "move-node-to-monitor left" ];
assert luaContains ''monitor = "l", follow = true'' && luaContains ''monitor = "l", follow = false'';
assert aero.desktop.binding.f == "fullscreen" && aero.desktop.binding.shift-f == "macos-native-fullscreen";
assert luaContains ''mode = "maximized"'' && luaContains ''mode = "fullscreen"'';
assert aero.resize.binding.enter == "mode desktop" && luaContains ''{ repeating = true }'';
assert rejects (compile { actions = { }; });
assert rejects (compile { actions = { escapeDesktop = _: "example"; extra = _: "example"; }; });
assert rejects (compile { deferred.escapeDesktop = "duplicate ownership"; });
assert rejects (compile { intent.bindings = [ fixture (fixture // { mods = [ "shift" "alt" ]; }) ]; });
assert rejects (compile { actions = { }; deferred.escapeDesktop = ""; });
assert rejects (spec.kanata.linuxKeyboard "/dev/input/event4");
assert (spec.kanata.linuxKeyboard "/dev/input/by-id/fixture-event-kbd").devices == [ "/dev/input/by-id/fixture-event-kbd" ];
true
