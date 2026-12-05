---
name: configure-app-theme
description: Configure application themes, fonts, wallpaper and terminal legibility for the shared macOS/NixOS workstation identity, including Termux SSH light mode.
---

# Configure workstation appearance

Treat theme configuration as part of installing a themeable app. Read
[Shared workstation appearance](references/shared-appearance.md) for the accepted
Shades of Purple target, OpenMono Nerd, static NeoHaskell-inspired wallpaper,
native exceptions, the Starship prompt, and session-local light mode for Termux
over SSH. An explicit new user choice takes precedence. A single-app request
does not authorize retheming every app. Planning requests change documentation only.

## Apply the identity

1. Inspect the owning configuration, accepted decisions and current official app
   theme documentation. Use [Consult Omarchy](../consult-omarchy/SKILL.md) before
   workstation recommendations. Separate the current implementation from the
   accepted target; older theme names are not fallback authority.
2. Prefer the pinned Home Manager program module. Keep external config and assets
   in the repository or pinned Nix inputs, force-linked through `home.file` or
   `xdg.configFile` where appropriate. Preserve one installation/configuration
   owner per tool and platform, and keep mutable app state writable outside
   managed files.
3. Prefer a vetted existing theme port. Otherwise translate the shared palette
   into documented app roles. Verify its actual colors, contrast and coverage;
   a matching name is insufficient. Report native limitations without changing
   the chosen app or silently replacing the palette. Do not introduce a theming
   framework solely to configure one application.
4. Check generated configuration and build the owning system before activation.
   During authorized implementation, activate the integrated system/Home Manager
   generation and verify the running theme, font, legibility and affected session
   behavior. For macOS follow [Activate Darwin](../activate-darwin/SKILL.md).
   For `uttunul` follow the [tower adoption runbook](../consult-omarchy/references/tower-adoption.md).
   Resolve the actual flake host rather than assuming a planned rename is live.
   Reload safely and preserve unsaved work.
5. For shared visual changes, use [Verify workstation appearance](../verify-workstation-appearance/SKILL.md)
   to review the live Hyprland lab result against Omarchy first. After translation,
   compare authorized neutral scenes from both active physical sessions before
   claiming parity. An installed desktop or a lab check is not physical visual evidence.

## Existing app mechanisms

These resources describe app-specific mechanics and historical implementation,
not permission to restore their former palettes or reinstall removed apps:

- [Ghostty and Neovim appearance](references/neovim.md): current files and safe
  runtime refresh. Apply the shared target when migrating these apps.
- [Discord appearance](references/discord.md): account-owned themes and service
  limitations. Preserve the later decision to use Vesktop instead of Discord.
- [Orca appearance](references/orca.md): historical profile storage and runtime
  verification, relevant only if Orca is explicitly requested again.
- [CurseForge on the tower](references/curseforge.md): tower-only application
  ownership, AppImage graphics compatibility, and live verification without
  replacing GNOME.

Herdr has custom theme support; inspect its current schema before translating
colors. Codex stores mutable trust/plugin/onboarding state alongside its theme
key. Preserve that state and use the owning TOML-preserving mechanism rather
than overwriting the whole config. CLI themes can affect syntax/diffs without
recoloring the full interface. Preserve active agent sessions instead of
restarting them just to apply appearance.

For wallpaper requests, read the shared reference before changing the asset or
application mechanism. Legacy wallpaper files and login enforcement describe
the old deployment, not the new image or authority to reinstate it.
