---
name: keyboard-reference
description: Show the Hyprland key map or legacy Mac keyboard reference for held-letter modifiers, text navigation and selection, app/window actions, and disable/recovery commands. Use for keyboard or chord cheat-sheet requests.
---

Use [Shared desktop input](../configure-keyboard/references/shared-desktop.md)
for the Hyprland-first rollout and recovery boundaries. For Hyprland in the lab or on `uttunul`, return
compact tables from [the Hyprland key map](references/keyboard.md#hyprland-key-map),
checking against `config/desktop-input/intent.nix` and the selected platform
translation. Label deferred actions and distinguish source, active generation,
and behavior tested in session. Do not apply the legacy Mac Kanata chords to
Hyprland. The lab profile does not enable Kanata capture or change firmware.

For the legacy Mac, return the relevant [remapper tables](references/keyboard.md#legacy-mac-remapper)
and recovery commands. Omit app-specific shortcuts unless expressly requested;
the global Herdr entry is part of the implemented desktop map.

For the legacy Mac remapper, explain hold-first timing once, distinguish movement from selection, and show
opposite-hand combinations. Include mirrored triggers and the physical emergency
stop. A reference request does not authorize changing or enabling remapping.

The reference is maintained by [configure-keyboard](../configure-keyboard/SKILL.md).
For the legacy Mac, when source is available, check `config/keyboard/layout.json`, `macos.json`, and
the recovery commands in `service.py` for drift. Resolve source paths from the
working dotfiles repository, not this skill's installed directory. If only the
installed reference is available, present it as the configured reference without
claiming live verification. Run `keyboard status` only when current status is
useful; a running service alone does not prove physical input capture.
