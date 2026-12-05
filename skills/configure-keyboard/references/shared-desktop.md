# Plan and migrate shared desktop input

## Read the current contract first

For the shared Mac and NixOS environment, use the resolution of [Definir el manejo común de ventanas, escritorios y atajos](https://plane.p.egregore.io/egregore/projects/e4709aa7-c911-4a7b-a9ec-f9eaa2bb905b/issues/47574b92-ac1d-477a-9cc3-7703bf073717/) and accepted amendments. That decision supersedes the earlier instruction to remove Kanata and the old keyboard contract where they conflict. The older references describe the existing implementation until migration, not the target design.

Hyprland is the desktop reference; verify it first in the local `desktop-lab` VM. On the tower, deploy through [integrated NixOS and Home Manager](../../consult-omarchy/references/tower-adoption.md) after preflight while keeping GNOME/GDM and the running session. An installed Hyprland session entry does not make Hyprland the active compositor or start its session services under GNOME. Distinguish source, active system generation, active graphical session, and tested input. AeroSpace and Hex remain deferred.

## Keep input and desktop ownership separate

Keep Kanata as the planned adjustable input mechanism, but do not enable capture in the lab or on the tower in this work. For a separately authorized Mac remapping migration, begin with Caps Lock tap Escape and hold Option on the Mac's Kinesis and internal keyboard. Leave other typing unchanged unless a later explicit request changes it. Preserve the Moonlander's firmware and its home-row modifiers. Inspect the events it actually emits before applying host remaps, and pass through firmware-owned behavior instead of interpreting it twice. Kanata on the tower is not permission to reflash or rewrite the Moonlander.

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

## Verify the implementation in the lab

`config/desktop-input/intent.nix` owns modal keys, workspaces and actions. Run
`nix eval --offline --file config/desktop-input/tests.nix` to check the base
translations, including reserved actions. The base still defers launcher, Herdr
and dictation; the assembled lab profile supplies launcher and Herdr, not dictation.
Check the assembled Lua and the launcher/Herdr Lua fixtures separately from the
base map. The [keyboard reference](../../keyboard-reference/references/keyboard.md#hyprland-key-map)
shows the implemented bindings, not live verification.

The implemented interfaces below name profile commands. Confirm the exact
build and active generation before treating any command as available:

| Entry | Implemented behavior |
| --- | --- |
| `workstation-apps` | Visible **Aplicaciones** button and Alt+Space return to typing and open Fuzzel's desktop-app search, not a command shell. Fuzzel is the bridge; retain the custom Rust launcher for future work. |
| `workstation-herdr` | Use Hyprland's single `workstation_show_herdr()` entry point. Reset mode, then focus or start the dedicated terminal (`com.mitchellh.ghostty.herdr`), with Zsh/Foot fallback and repeated-start protection. No session autostart. The regular Ghostty entry opens normal Zsh. |
| `workstation-notifications` | Access Swaync history and manual Do Not Disturb through the launcher. Do not promise fullscreen behavior until tested. |
| `workstation-session` | Separate session menu: manual lock, confirmed logout or cancel. Cancel never acts. Test lock and logout in the synthetic VM by default; disruptive tests in a physical session require specific authorization. |
| `workstation-desktop-help` | Find the desktop key map through the launcher; it does not change application or Vim mappings. |
| `workstation-desktop-smoke` | Read-only, sanitized checks. A clean smoke report does not verify physical input or visuals. |

Use the tower's pinned, NixOS-integrated Home Manager `wayland.windowManager.hyprland` with Lua
(`configType = "lua"`, `extraConfig`) and its native systemd hooks. Tie the
Wayland services to `wayland.systemd.target = "hyprland-session.target"`, not to
GNOME. The GTK authentication agent (`polkit-gnome.service`) is also scoped to
`hyprland-session.target`, replacing the proposed Hyprpolkitagent path to avoid
the GBM dependency in the VM. It does not configure Hyprlock PAM. Import only
explicit environment variables. A reload does not necessarily
run startup hooks; confirm service and target state without restarting the
compositor. The configured 600-second DPMS timer with inhibitors is display
power only. It does not configure idle/resume lock or automatic suspension;
manual locking is separate. Verify elapsed-time behavior independently.

The pinned AeroSpace registers only explicit hotkeys. Unlike the native Hyprland
`catchall` submap binding, it does not swallow unassigned keys. Treat that as a
cutover blocker, not as permission to add a global input tap, blanket interception,
or an undocumented change to the accepted behavior. Neither serializer nor an
isolated Lua check proves native input, replay/repeat, shortcuts or accessibility.

### Independent desktop recovery (for an authorized rehearsal)

- Open an independent native Terminal.app before handing over the Mac; do not
  depend on the app launcher, Herdr hotkey, or the manager's key bindings for the
  recovery command. Confirm Terminal can be reached by keyboard and the CLI
  resolves in that session. For a responsive server, `aerospace enable off`
  reveals hidden-workspace windows and releases the manager's keys. Use
  `aerospace enable on` from Terminal to restore the `main` mode. `enable off`
  is not a permanent launchd disable.
- If using Home Manager's launch agent, use it as the sole service owner and set
  `programs.aerospace.launchd.keepAlive = false` (default is true). A hung
  AeroSpace cannot serve its CLI. From the independent terminal, inspect
  `launchctl print "gui/$(id -u)/org.nix-community.home.aerospace"`; for the confirmed
  managed target the service fallback is `launchctl bootout
  "gui/$(id -u)/org.nix-community.home.aerospace"`. Explicit restore uses
  `launchctl bootstrap "gui/$(id -u)"
  "$HOME/Library/LaunchAgents/org.nix-community.home.aerospace.plist"`.
  Do not assume force-stopping a hung process restores hidden windows like
  `enable off` does. Verify the app/terminal path before trying a service stop.
- On Hyprland with the Lua config, a terminal with the correct compositor
  instance can request `hyprctl eval 'hl.dispatch(hl.dsp.submap("reset"))'`.
  This is outside the modal key path but still requires the compositor to respond.
  Do not exit or restart Hyprland as an escape. For a compositor hang, a separate
  console or agent can diagnose, but this design cannot recover the graphical
  keyboard in a hung compositor without interrupting the session.

### Preserve input disable at the handover

- Keep `/var/db/org.nick.keyboard/disabled.json` and the existing `active` journal
  outside generations. The current service latches disable before stopping and
  detects an interrupted capture on startup. A replacement must honor a read
  error as disabled, check before spawning, latch on engine exit (including zero),
  and clear the latch only on explicit enable. A missing socket or an unreadable
  state is not authorization to start. Do not copy the JSON into the Nix store,
  reset it in activation, or use an old runner as a prerequisite for the new map.
- NixOS's stock Kanata unit supplies `input`/`uinput` access, starts from
  `multi-user.target`, and has no persistent disabled latch. `Restart=no` alone
  cannot preserve bypass across boot or generation changes. Before wiring a unit,
  verify a stable device path and a durable fail-off start guard. The upstream
  bypass raises `SIGTERM` on Linux, also used for normal systemd stop; do not assume
  an exit status alone distinguishes the emergency gesture. Rehearse normal and
  emergency stop, new generations and explicit recovery before transferring capture.
  The initial Linux candidate does not map firmware-produced keys.

## Keep lock, display power, and sleep distinct

Apply the accepted per-host policy rather than an upstream default. The tower has no automatic session locking, including resume, while graphical login after boot still requires a password. Mac idle locking is battery-only; suspend locking remains enabled on both power sources. Plugging in power does not unlock an already locked session. Screen-off timers do not authorize sleep. Keep the tower's manual-only suspension and the Mac's existing suspension policy.

Read the current tracker resolution for exact timers and bindings. Preserve app inhibitors where selected, and verify power-source transitions without inventing a new sleep policy. Defer native-fullscreen and Spaces setting changes that require logout to an authorized interruption. Keep built-in accessibility escapes usable and report actual key conflicts instead of silently removing required actions.
