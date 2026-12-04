# Shared workstation appearance

This is the accepted target for djynxx (macOS) and uttunul (NixOS), not a claim that the current configuration already implements it. The canonical decision is [Elegir la identidad visual común del escritorio y las aplicaciones](https://plane.p.egregore.io/egregore/projects/e4709aa7-c911-4a7b-a9ec-f9eaa2bb905b/issues/e37cd22a-6b89-4b1b-8384-5355e638e323/). Later explicit user choices take precedence.

## Identity and native exceptions

Use the original [Shades of Purple](https://shadesofpurple.pro/) as the shared reference, with a fixed dark desktop. Its purple ground and yellow contrast are intentional; do not reduce it to a generic dark theme with a purple accent. Consult the current upstream palette before translating app roles. Cyberdream/scarlet and the earlier GitHub Dark exceptions are superseded target choices, not fallback authority.

Apply the identity to Ghostty, Neovim, the custom textual Rust launcher, and other chosen applications that support themes. Preserve native appearance where custom themes are unsupported. Keep original application icons. Do not recolor website content, replace applications, patch native macOS appearance, or add a runtime theme controller to obtain pixel identity. Keep syntax, error, success, warning, selection and diff roles distinguishable.

Shared intent belongs in the feature's Nix source with small app/platform translations. A theme port is an implementation choice, not a reason to change editors or launchers. Inspect official ports first; vet community ports or adapt supported color roles when necessary. Do not silently substitute a different palette when coverage is incomplete.

## Fonts and legibility

Use [OpenMono Nerd](https://github.com/anomalyco/openmono), family name `OpenMono Nerd`, for Ghostty, code displayed in the terminal, and the textual launcher. Keep code ligatures enabled. Preserve native fonts for general application interfaces. Pin the font through Nix; a release, package or derivation remains an execution choice.

Preserve the preference for large text. Ghostty's existing configured size 24 is a starting point, not a universal cross-platform pixel specification. Match comfortable perceived size across display scale factors. Verify Spanish accents, English, Cyrillic, Nerd Font icons, operator ligatures, column alignment, and actual application rendering without clipping or faint essential text.

## Session-local terminal appearance

The desktop stays dark. Provide manual light/dark selection for an individual terminal session so a color e-ink tablet using Termux over SSH can use a high-contrast light profile without retheming other sessions or the workstation. The light profile need not be an official Shades of Purple variant; prioritize legibility over palette imitation. Keep normal text, cursor, selection, errors and changes readable without relying on color alone.

Separate emulator colors from application colors. Terminal OSC sequences can change a session's foreground, background, cursor and indexed palette over SSH, but truecolor applications may paint independent colors. Termux implements OSC color set/query/reset operations. Verify the installed client's behavior and coordinate shell tools and Neovim with the selected session appearance. Do not claim every running TUI automatically follows a terminal palette change.

Keep the control session-scoped and reversible, preserving the prior client appearance when appropriate. Do not write global Termux color preferences or shared host configuration as the session toggle. Command names, session state, light preset and application refresh mechanics are delegated implementation choices. Test two simultaneous SSH sessions with opposite modes and check that switching one does not change the other or the desktop. Test reconnect/reset behavior and clearly report clients or running applications that cannot follow safely. This agreement does not authorize provisioning or taking over the tablet.

## Static wallpaper and effects

Use the same static abstract artwork on both hosts, based on the [NeoHaskell hero relief](https://neohaskell.org/images/home/hero-relief.webp): angular beveled violet/magenta forms and a luminous cyan channel, with dark breathing room. Produce wallpaper artwork rather than a webpage screenshot, with no text or logo. Adapt crops or resolution for each display while preserving the same scene and aspect ratio without stretching. The composition and exports are execution work; verify source licensing/reuse rights before publication.

Manage the accepted asset and its native application through Nix/Home Manager. Preserve this deliberate common choice instead of reinstating old wallpaper artwork or its obsolete enforcement mechanism. No video wallpaper, animated-background application, scheduled rotation or dynamic wallpaper service is required. This supersedes the briefly considered video option.

Use opaque working surfaces, small window gaps, brief animations and no blur or continuous decorative effects. Accept native corner and shadow differences. Make focus and desktop-mode state clearly visible and distinguishable from ordinary typing and error states.

## Shared desktop bar

Use SketchyBar at the top on macOS and Waybar at the top on NixOS. Follow the [macOS-first adaptation policy](../../consult-omarchy/references/adaptation.md#design-shared-desktop-interfaces-on-macos-first): design with SketchyBar and AeroSpace as the reference, then match the layout and interactions in Waybar. Keep the native Mac menu bar on automatic hide. Keep the native Dock on the left at minimum size with automatic hide. Caelestia is not the reference.

Show the active workspace number at the left. Show the desktop mode or submode name only while it is active. Put the clock and pending-update indicator at the right. Omit a permanent tray, window titles, and extra widgets from the initial bar. The mode indicator must be readable where the user is working and must not steal focus. The workspace number refers to the same ten global workspaces, not a separate set per monitor. If the bar offers a workspace selector, selecting a workspace focuses its owning monitor instead of moving it.

Use the same update action on both bars. Opening the indicator shows what is pending without starting an update. The explicit `sysupdate` action starts the update on that machine. Keep last confirmed pending information distinct from a new check that could not verify it. The [update policy](../../consult-omarchy/references/agent-operated-updates.md#notify-without-installing) owns detection and scheduling.

Keep Notification Center and Focus native on macOS. Use SwayNotificationCenter as the dedicated notification daemon on NixOS, separate from Waybar. Provide dismissible recent local history and Do Not Disturb, with keyboard access. Incoming notices do not take focus. Verify that an ordinary notice during fullscreen gaming is recoverable in history without interrupting play. Test the actual macOS menu reveal, notch, monitor changes, and fullscreen behavior instead of assuming it matches Wayland. Preserve SIP, native accessibility, and the standalone app launcher.

## Zsh prompt

Use [Starship](https://starship.rs/) in interactive Zsh on both hosts. Manage one shared configuration through Home Manager. Use two left-aligned lines: context above, input below. Keep the repository name and current directory visible when shortening a path. Show the machine running Zsh only over SSH. Omit the usual username.

In Git repositories, show the branch and distinct marks for local changes and conflicts. Omit counts, stash, and ahead or behind status. Use different symbols for Vim insert and normal modes. Display a nonzero exit code separately so switching modes does not hide a failure. Omit language versions, active environments, the clock, and command duration.

Keep the prompt legible in Shades of Purple and the session-local light profile. Make essential signals distinguishable without color. Render without network requests. Check actual responsiveness and rendering in Ghostty, narrow Herdr panes, and SSH. Test mode changes after a failed command, then confirm that opposite light and dark SSH sessions remain independent.

## Verification boundary

Planning changes documentation and tracker records only. Implement theme assets, runtime settings and wallpaper in the authorized execution task. After implementation, verify generated definitions for both platforms and the affected running apps on each machine; activation on one host is not proof for the other. Inspect actual colors and text rather than trusting a theme name. Preserve unsaved work and report native limitations explicitly.
