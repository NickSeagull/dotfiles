# Keyboard reference

## Legacy Mac remapper

Hold the first key for **170 ms**, then press the action key with the opposite
hand. Tapping types the ordinary character. Another key before the threshold
cancels that hold until release, except another home-row modifier can join a
pending modifier hold. Existing physical modifier shortcuts still work.

## Home-row modifiers

| Modifier | Left-hand hold | Right-hand hold |
| --- | --- | --- |
| Shift | `a` | `;` |
| Control | `s` | `l` |
| Option ⌥ | `d` | `k` |
| Command ⌘ | `f` | `j` |

For example, hold `j`, then tap `c` to copy with Command+C. Modifiers also stack:
hold **`j` + `k`** for **Command+Option**, then press the shortcut key. Each key
needs its own 170 ms hold; press them together or in either order. Releasing one
leaves the other active. Same-hand combinations are supported. `h` is selection,
not Option.

## Text navigation and selection

| Action | Move: hold + action | Select: hold + action |
| --- | --- | --- |
| Left | `z` + `h` | `g` + `h` |
| Down | `z` + `j` | `g` + `j` |
| Up | `z` + `k` | `g` + `k` |
| Right | `z` + `l` | `g` + `l` |
| Previous word | `/` + `b` | `h` + `b` |
| Next word | `/` + `w` or `e` | `h` + `w` or `e` |
| Line start | `z` + `0` | `g` + `0` |
| Line end | `/` + `4` | `h` + `4` |

Word movement uses native macOS Option+arrow behavior; `w` and `e` are aliases.
Line start/end use Command+arrow. Selection adds Shift internally, so no third
physical key is needed. Hold an action key to repeat movement or selection;
release the trigger to stop immediately.

## Apps and windows

| Hold + action | Result |
| --- | --- |
| `,` + `b` | Launch or focus Zen |
| `,` + `t` | Launch or focus Ghostty |
| `,` + `e` | Launch or focus VS Code |
| `c` + `o` | Launch or focus Orca |
| `m` + `t` | Launch or focus Telegram |
| `m` + `e` | Launch or focus Element |
| `b` + `n` | Launch or focus Notion |
| `b` + `o` | Launch or focus Obsidian |
| `x` + `h` / `l` | Previous / next app |
| `x` + `j` / `k` | Next / previous window in the current app |

App/window actions fire once per action-key press. Keep the window layer held
and press again to continue cycling in a stable order. Focusing an already
focused app does not hide or quit it.

## Mirrored layer triggers

Both triggers activate the same action set; choose the one opposite the action
hand. The tables above show the intended opposite-hand combinations.

| Layer | Left-hand hold | Right-hand hold |
| --- | --- | --- |
| Text navigation | `z` | `/` |
| Text selection | `g` | `h` |
| Windows | `x` | `.` |
| Common apps | `c` | `,` |
| Messaging | `v` | `m` |
| Notes/reference | `b` | `n` |

Mapped actions take precedence over a key's modifier or layer-trigger role.
Unassigned keys do nothing inside a layer. Releasing its trigger exits the layer.

## Disable and recovery

| Key or command | Result |
| --- | --- |
| **Physical Left Control+Space+Escape** | Emergency stop; restore ordinary typing and persistently disable remapping |
| `keyboard disable` | Stop capture and persistently disable remapping |
| `keyboard enable` | Explicitly re-enable after checking prerequisites |
| `keyboard status` | Show disable reason, engine/runner state, and Accessibility permission |
| `keyboard permissions` | Request the action helper's Accessibility prompt |

Engine/runner failure also restores ordinary input and latches disable. Restarting
a service does not clear it; use explicit enable after resolving the cause.

## Hyprland key map

This map describes `config/desktop-input/intent.nix` as selected in the lab and
in the [tower's integrated profile](../../consult-omarchy/references/tower-adoption.md).
Check the active generation and compositor before applying it: an installed
Hyprland profile does not make these bindings available in GNOME. Lab tests do
not establish physical input coverage. AeroSpace translation remains pending;
Hyprland owns these bindings, not Kanata.

| From | Key | Action |
| --- | --- | --- |
| Typing | Alt+Enter | Enter desktop mode |
| Any mode | Alt+Space | Back to typing, then open Fuzzel desktop apps (also **Aplicaciones** in the bar) |
| Any mode | Alt+Shift+Space | Back to typing, then show or start dedicated Herdr |
| Any mode | Alt+Shift+Escape | Non-terminating desktop escape; return to typing |
| Desktop or submode | Escape | Return to typing; Escape stays ordinary in typing |
| Desktop | H/J/K/L | Focus left/down/up/right |
| Desktop | Shift+H/J/K/L | Move window left/down/up/right |
| Desktop | 1-9, 0 | Focus global workspace 1-9, 10 |
| Desktop | Tab | Previous workspace |
| Desktop | T / F / Shift+F / Q | Float toggle / maximize / fullscreen / close window |
| Desktop | R / W / Shift+W / M / S | Enter resize / move / send / monitor / workspace submode |
| Resize | H/J/K/L | Shrink width / grow height / shrink height / grow width |
| Resize | Enter | Return to desktop mode |
| Move or send | 1-9, 0 / H/J/K/L | Transfer window to workspace 1-10 or directional monitor; move follows, send stays |
| Monitor | H/J/K/L | Focus directional monitor |
| Workspace | H/J/K/L | Transfer workspace to directional monitor |

Alt+F10 dictation is reserved, not wired in this rollout. The modal catchall
suppresses unassigned keys in Hyprland, not in ordinary typing. The intended
physical Kanata bypass for input capture is distinct from desktop escape and is
not a Hyprland binding. See [independent recovery](../../configure-keyboard/references/shared-desktop.md#independent-desktop-recovery-for-an-authorized-rehearsal)
for compositor and AeroSpace limits.
