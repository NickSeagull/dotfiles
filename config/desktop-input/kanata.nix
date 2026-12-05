{
  macos = ''
    (defcfg
      macos-dev-names-include ("Advantage2 Keyboard" "Apple Internal Keyboard / Trackpad")
      process-unmapped-keys yes)
    (defsrc caps)
    (deflayer typing (tap-hold-press 0 200 esc lalt))
  '';

  # Shape of services.kanata.keyboards.<name>, not a running service. An empty
  # device list in that module would grab every keyboard, including unmeasured devices.
  linuxKeyboard = device:
    assert builtins.match "/dev/input/by-(id|path)/[^/]+-event-kbd" device != null;
    {
      devices = [ device ];
      extraDefCfg = "process-unmapped-keys no";
      config = ''
        (defsrc)
        (deflayer typing)
      '';
    };
}
