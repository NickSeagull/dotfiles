# Plan and migrate shared desktop input

## Read the current contract first

For the shared Mac and NixOS environment, use the resolution of [Definir el manejo común de ventanas, escritorios y atajos](https://plane.p.egregore.io/egregore/projects/e4709aa7-c911-4a7b-a9ec-f9eaa2bb905b/issues/47574b92-ac1d-477a-9cc3-7703bf073717/) and accepted amendments. That decision supersedes the earlier instruction to remove Kanata and the old keyboard contract where they conflict. The older references describe the existing implementation until migration, not the target design.

Planning is not deployment. Do not describe the new bindings, Linux service, or recovery operations as installed until execution verifies them.

## Keep input and desktop ownership separate

Keep Kanata on both machines as the adjustable input mechanism. Begin with Caps Lock tap Escape and hold Option on the Mac's Kinesis and internal keyboard. Leave other typing unchanged unless a later explicit request changes it. Preserve the Moonlander's firmware and its home-row modifiers. Inspect the events it actually emits before applying host remaps, and pass through firmware-owned behavior instead of interpreting it twice. Kanata on the tower is not permission to reflash or rewrite the Moonlander.

Keep the old held-letter action layers and host home-row modifiers out of the new starting map. Reusing Kanata does not preserve the old GUI runner, layer protocol, timing values, or application bindings. Retire only infrastructure no longer needed by the new ownership, after safe cutover checks.

AeroSpace and Hyprland own native desktop modes, window actions, workspace actions, and their global bindings. Express shared intent in the common Nix feature and generate the native configurations through the owning modules. Kanata handles input interpretation, not a second desktop controller. Each chord has one owner.

Keep the ten workspace identities global to each machine. Desktop mode uses HJKL, independently of text alphabet. Preserve ordinary application and Vim keys outside that mode. Make the active mode visible using the separately selected desktop presentation; the visibility requirement does not select a bar or theme.

## Respect the latest dictation amendment

Dictation uses Alt+F10 as a toggle only. It no longer requires hold-to-talk. Escape cancels an active recording without pasting, but remains an ordinary application key when no recording or desktop mode owns it. Do not bind a permanent global Escape consumer. On Wayland, verify conditional compositor ownership rather than assuming Hex can grab that key itself. Separate cancellation of a recording from transcription already in progress, and test the actual supported boundary.

Leave desktop mode before opening an application, launcher, or dictation. Verify that paste reaches the intended focused field without sending or executing text. Keep the desktop entry, launcher entry, and dictation entry distinct; upstream defaults are not authority to give one chord to two owners.

## Verify safe cutover and recovery

Inspect the current source, enabled or intentionally disabled state, services, devices, and permissions before changing input capture. Use the existing operational references for the old implementation only while it is actually present. Discover the real Linux service, device selection, virtual-input permissions, and stop procedure during execution. Do not copy launchd commands or macOS driver assumptions onto NixOS.

Keep remapping disable separate from desktop escape. The physical Left Control+Space+Escape bypass belongs to input recovery; Alt+Shift+Escape belongs to manual desktop escape. Verify that the input bypass remains reachable with the real keyboards, restores usable ordinary input, and leaves capture disabled until explicitly enabled. Preserve deliberate disable state. No automatic rollback or update-repair subsystem is implied.

AeroSpace can reveal hidden-workspace windows when disabled, but its own bindings then stop intercepting input. A recovery binding owned only by a disabled or hung manager cannot re-enable it. Verify an independent terminal or agent path and the service restart policy. Never stop Hyprland as the equivalent escape action, because that terminates the graphical session and risks open work. Use native non-terminating operations, with explicit platform limits.

Check tap versus hold, early overlapping presses, repeat, release cleanup, physical modifiers, and external-device reconnects. Verify generated definitions for both platforms and the actual affected runtimes. Check startup and safe reload without forcing logout or interrupting unsaved work. Report the scope of simulated and physical checks separately.

## Keep lock, display power, and sleep distinct

Apply the accepted per-host policy rather than an upstream default. The tower has no automatic session locking, including resume, while graphical login after boot still requires a password. Mac idle locking is battery-only; suspend locking remains enabled on both power sources. Plugging in power does not unlock an already locked session. Screen-off timers do not authorize sleep. Keep the tower's manual-only suspension and the Mac's existing suspension policy.

Read the current tracker resolution for exact timers and bindings. Preserve app inhibitors where selected, and verify power-source transitions without inventing a new sleep policy. Defer native-fullscreen and Spaces setting changes that require logout to an authorized interruption. Keep built-in accessibility escapes usable and report actual key conflicts instead of silently removing required actions.
