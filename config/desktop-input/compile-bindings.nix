{ intent, keyName, actions, deferred }:
let
  bindings = map (binding: binding // { mods = builtins.sort builtins.lessThan binding.mods; }) intent.bindings;
  ids = builtins.attrNames (builtins.groupBy (binding: binding.action) bindings);
  assigned = builtins.attrNames actions;
  pending = builtins.attrNames deferred;
  registered = builtins.attrNames (actions // deferred);
  duplicates = builtins.filter (id: builtins.hasAttr id deferred) assigned;
  missing = builtins.filter (id: !(builtins.hasAttr id (actions // deferred))) ids;
  unused = builtins.filter (id: !(builtins.elem id ids)) registered;
  byMode = builtins.groupBy (binding: binding.mode) bindings;
  collisions = builtins.concatMap (mode:
    let byKey = builtins.groupBy keyName byMode.${mode};
    in map (k: "${mode}:${k}") (builtins.filter (k: builtins.length byKey.${k} > 1) (builtins.attrNames byKey))
  ) (builtins.attrNames byMode);
  fail = problem: values: throw "desktop-input: ${problem}: ${builtins.concatStringsSep ", " values}";
in
if duplicates != [ ] then fail "actions both translated and deferred" duplicates
else if missing != [ ] then fail "missing action translations" missing
else if unused != [ ] then fail "unknown action translations" unused
else if collisions != [ ] then fail "duplicate native chords" collisions
else if builtins.any (id: !builtins.isString deferred.${id} || deferred.${id} == "") pending then
  throw "desktop-input: deferred actions must have a reason"
else {
  inherit deferred;
  byMode = builtins.mapAttrs (_: modeBindings:
    map (binding: {
      key = keyName binding;
      inherit (binding) action;
      command = actions.${binding.action} binding.arg;
    }) (builtins.filter (binding: builtins.hasAttr binding.action actions) modeBindings)
  ) byMode;
}
