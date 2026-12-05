# Shared workstation appearance

This is the accepted target for djynxx (macOS) and uttunul (NixOS), not a claim that the current configuration already implements it. The canonical decision is [Elegir la identidad visual común del escritorio y las aplicaciones](https://plane.p.egregore.io/egregore/projects/e4709aa7-c911-4a7b-a9ec-f9eaa2bb905b/issues/e37cd22a-6b89-4b1b-8384-5355e638e323/). Later explicit user choices take precedence.

## Identity and native exceptions

Use the original [Shades of Purple](https://shadesofpurple.pro/) as the shared reference, with a fixed dark desktop. Its purple ground and yellow contrast are intentional; do not reduce it to a generic dark theme with a purple accent. Consult the current upstream palette before translating app roles. Cyberdream/scarlet and the earlier GitHub Dark exceptions are superseded target choices, not fallback authority.

Apply the identity to Ghostty, Neovim, the custom textual Rust launcher, and other chosen applications that support themes. Preserve native appearance where custom themes are unsupported. Keep original application icons. Do not recolor website content, replace applications, patch native macOS appearance, or add a runtime theme controller to obtain pixel identity. Keep syntax, error, success, warning, selection and diff roles distinguishable.

Shared intent belongs in the feature's Nix source with small app/platform translations. A theme port is an implementation choice, not a reason to change editors or launchers. Inspect official ports first; vet community ports or adapt supported color roles when necessary. Do not silently substitute a different palette when coverage is incomplete.

GTK theme settings alone do not set the dark appearance of libadwaita apps such as Nautilus. The Linux desktop profile may manage exactly one dconf preference for appearance: `org/gnome/desktop/interface` → `color-scheme = "prefer-dark"`, following [Omarchy's GNOME theme integration](https://github.com/basecamp/omarchy/blob/c0019dd/bin/omarchy-theme-set-gnome). This is a per-user setting, not a Hyprland-only setting: after integrated activation it also affects GNOME apps that honor it for that user. No other dconf appearance preferences are managed by the desktop profile. NixOS retains GNOME/GDM, and Hyprland-only user services stay scoped to `hyprland-session.target`.

## Fonts and legibility

Use [OpenMono Nerd](https://github.com/anomalyco/openmono), family name `OpenMono Nerd`, for Ghostty, code displayed in the terminal, and the textual launcher. Keep code ligatures enabled. Preserve native fonts for general application interfaces. `config/ghostty/openmono-nerd.nix` pins the upstream release and preserves the included licenses. `config/ghostty/default.nix` selects the exact family and the bundled Shades Of Purple palette with overrides for the original editor background and selection contrast. On macOS, Home Manager owns the native config link and Homebrew still owns the Ghostty app. On Linux, use the Home Manager Ghostty module.

Preserve the preference for large text. Ghostty's source selects 16 on Linux and 24 on macOS; neither is a universal cross-platform pixel specification. Match comfortable perceived size across display scale factors. Verify Spanish accents, English, Cyrillic, Nerd Font icons, operator ligatures, column alignment, and actual application rendering without clipping or faint essential text.

## Session-local terminal appearance

The desktop stays dark. Provide manual light/dark selection for an individual terminal session so a color e-ink tablet using Termux over SSH can use a high-contrast light profile without retheming other sessions or the workstation. The light profile need not be an official Shades of Purple variant; prioritize legibility over palette imitation. Keep normal text, cursor, selection, errors and changes readable without relying on color alone.

Separate emulator colors from application colors. Terminal OSC sequences can change a session's foreground, background, cursor and indexed palette over SSH, but truecolor applications may paint independent colors. Termux implements OSC color set/query/reset operations. Verify the installed client's behavior and coordinate shell tools and Neovim with the selected session appearance. Do not claim every running TUI automatically follows a terminal palette change.

Herdr keeps `theme.name = "terminal"` and `auto_switch = false` so its interface follows the attached terminal, not the server's desktop. Linux adds only `theme.custom.surface_dim = "reset"`: Herdr uses the terminal's default foreground for the active tab label and other foreground uses of that token, and the default background where the token is used as a background. This is not a fixed palette or an ANSI palette change; the Mac configuration is unchanged. After managing the file, validate with `herdr config check` and apply with `herdr server reload-config` without restarting sessions. Herdr 0.9.4 documents a resize or `SIGWINCH` to the attached client, not the server, to reread OSC palette changes that do not send an appearance notification. That behavior still needs verification in the actual Termux client.

Keep the control session-scoped and reversible, preserving the prior client appearance when appropriate. Do not write global Termux color preferences or shared host configuration as the session toggle. Command names, session state, light preset and application refresh mechanics are delegated implementation choices. Test two simultaneous SSH sessions with opposite modes and check that switching one does not change the other or the desktop. Test reconnect/reset behavior and clearly report clients or running applications that cannot follow safely. This agreement does not authorize provisioning or taking over the tablet.

## Static wallpaper and effects

Use the same static abstract artwork on both hosts, based on the [NeoHaskell hero relief](https://neohaskell.org/images/home/hero-relief.webp): angular beveled violet/magenta forms and a luminous cyan channel, with dark breathing room. Produce wallpaper artwork rather than a webpage screenshot, with no text or logo. Adapt crops or resolution for each display while preserving the same scene and aspect ratio without stretching. The composition and exports are execution work; verify source licensing/reuse rights before publication.

The Linux profile renders the static asset declaratively and applies it with
Swaybg via `workstation-wallpaper.service`, scoped to `hyprland-session.target`.
Swaybg uses Wayland shared-memory buffers rather than requiring a GBM render
node in the VM; it replaces the proposed Hyprpaper path. Inspect the active
generation and service when checking the running wallpaper.

Manage the accepted asset and its native application through Nix/Home Manager. Preserve this deliberate common choice instead of reinstating old wallpaper artwork or its obsolete enforcement mechanism. No video wallpaper, animated-background application, scheduled rotation or dynamic wallpaper service is required. This supersedes the briefly considered video option.

Use opaque working surfaces, small window gaps, brief animations and no blur or continuous decorative effects. Accept native corner and shadow differences. Make focus and desktop-mode state clearly visible and distinguishable from ordinary typing and error states.

## Shared desktop bar

For this rollout, [verify Hyprland first](../../consult-omarchy/references/adaptation.md#design-the-desktop-on-hyprland-first).
The implemented Hyprland profile uses a top Waybar: active workspace and visible
**Aplicaciones** at left, mode/submode only while active, clock at right. Omit
permanent tray, window titles, extra widgets and any unverified update indicator.
App discovery uses Fuzzel's desktop entries; use native UI fonts for the bar and
OpenMono Nerd for Fuzzel. The workspace number refers to the same ten global
workspaces. If the bar offers selection, focus the workspace's owning monitor
without moving it. The mode indicator must not steal focus.

SketchyBar/AeroSpace translation is pending. Preserve the native Mac menu bar on
automatic hide and Dock at minimum size, left and automatically hidden. Caelestia
is not the reference. The [update policy](../../consult-omarchy/references/agent-operated-updates.md#notify-without-installing)
owns update detection. A future indicator uses the same action on both bars:
opening it shows pending updates without installing. Keep last confirmed pending
information distinct from a new check that failed to verify it. Only explicit
`sysupdate` starts an update on that machine.

Keep Notification Center and Focus native on macOS. Use SwayNotificationCenter as the dedicated notification daemon on NixOS, separate from Waybar. Provide dismissible recent local history and Do Not Disturb, with keyboard access. Incoming notices do not take focus. A fullscreen notice must remain recoverable in history without interrupting play. Test that requirement in the live session; do not claim it is met without runtime evidence. Test the actual macOS menu reveal, notch, monitor changes, and fullscreen behavior instead of assuming it matches Wayland. Preserve SIP, native accessibility, and the standalone app launcher.

## Zsh prompt

Use [Starship](https://starship.rs/) in interactive Zsh on both hosts. Manage one shared configuration through Home Manager. Use two left-aligned lines: context above, input below. Keep the repository name and current directory visible when shortening a path. Show the machine running Zsh only over SSH. Omit the usual username.

In Git repositories, show the branch and distinct marks for local changes and conflicts. Omit counts, stash, and ahead or behind status. Use different symbols for Vim insert and normal modes. Display a nonzero exit code separately so switching modes does not hide a failure. Omit language versions, active environments, the clock, and command duration.

Keep the prompt legible in Shades of Purple and the session-local light profile. Make essential signals distinguishable without color. Render without network requests. Check actual responsiveness and rendering in Ghostty, narrow Herdr panes, and SSH. Test mode changes after a failed command, then confirm that opposite light and dark SSH sessions remain independent.

## Verification boundary

Planning changes documentation and tracker records only. Implement theme assets, runtime settings and wallpaper in the authorized execution task. After implementation, verify generated definitions for both platforms and the affected running apps on each machine; activation on one host is not proof for the other. Inspect actual colors and text rather than trusting a theme name. Preserve unsaved work and report native limitations explicitly.
