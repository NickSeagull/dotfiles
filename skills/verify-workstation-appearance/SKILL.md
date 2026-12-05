---
name: verify-workstation-appearance
description: Review the initial Hyprland desktop against Omarchy using fresh live screenshots, and compare the active Mac and NixOS results before claiming shared visual parity.
---

# Verify shared workstation appearance

1. Read the [capture and comparison procedure](references/remote-comparison.md).
2. Review fresh synthetic scenes from the Hyprland lab VM first, against an official Omarchy
   reference. Record the active generation, source and scale before comparing.
3. For the physical tower, follow the [tower adoption runbook](../consult-omarchy/references/tower-adoption.md)
   for activation and runtime checks. An installed Hyprland entry is not an active
   Hyprland session. Capture a physical scene only when the intended session is
   already active and the neutral scene and capture are authorized; do not switch
   from GNOME just for evidence. After Mac translation, compare equivalent scenes
   from both hosts before claiming parity. Lab images do not verify the tower.
   Report activation, interaction tests, visual review and parity separately.

The bidirectional capture mechanism is not deployed by this skill. Until it is implemented and tested, report remote capture as unavailable instead of substituting an old image or a build.
