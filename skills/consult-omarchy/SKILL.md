---
name: consult-omarchy
description: Investigate Omarchy before asking workstation setup questions or recommending tools and behavior in these dotfiles. Adapt its solutions to shared macOS and NixOS configuration.
---

# Consult Omarchy first

1. Read the accepted decisions for the current effort. Apply the [adaptation policy](references/adaptation.md) for shared Nix features, agent-operated changes, and Hyprland-first desktop interface design for this rollout. For `sysupdate`, conflicts or reminders, also read the [update policy](references/agent-operated-updates.md). For installation, remote access, suspension or Wake-on-LAN, read the [remote access policy](references/remote-access.md). For keyboard remapping, desktop modes, dictation bindings or input recovery, read [Shared desktop input](../configure-keyboard/references/shared-desktop.md); it owns the later Kanata and toggle-only amendments. For bars, notifications, themes, fonts, wallpaper, or terminal light/dark behavior, read [Shared workstation appearance](../configure-app-theme/references/shared-appearance.md).
2. Inspect the relevant implementation and documentation in the [official Omarchy repository](https://github.com/omacom/omarchy). Resolve a revision before citing source files. Read only the components needed for the question.
3. Explain what Omarchy does, what transfers to both machines, and what needs a different implementation. Distinguish an installed package from configured behavior and verified runtime behavior.
4. Recommend an adaptation before asking the user. Ask together only the material questions that remain unanswered. Accepted choices stay settled unless the user changes them.
5. Save research snapshots under ignored `.agents-state/docs/`. Record accepted decisions in the effort's canonical tracker, not in this skill. If the source is unavailable or has no relevant solution, state that limit and investigate alternatives.

For local Hyprland trials, use the [desktop lab runbook](references/desktop-lab.md). For an authorized physical `uttunul` deployment, use the [tower adoption runbook](references/tower-adoption.md).

During planning, inspect sources without running their installers or changing workstation configuration. For a staged workstation migration, use the [migration checkpoints](references/migration-checkpoints.md) to separate preparation, activation, handover, and verification.
