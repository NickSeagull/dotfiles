# Compare live workstation screenshots

1. Verify Hyprland in the [local `desktop-lab` VM](../../consult-omarchy/references/desktop-lab.md) first. The VM trial captures only the guest; a separate physical capture requires an authorized neutral scene in an already active Hyprland session. Use the [accepted appearance
   and native exceptions](../../configure-app-theme/references/shared-appearance.md).
   Compare against an official Omarchy image, recording the URL, source revision
   or date when available, and limits if its version or scale differs. Source
   inspection and recreated Omarchy images are not visual comparisons.
2. Prepare synthetic scenes: empty desktop; Fuzzel with Ghostty and Herdr;
   test terminal plus another app; desktop and resize modes; notification center
   with synthetic text. Verify the mode label clears on return to typing. Capture
   only authorized neutral scenes; close only fixtures and restore the prior focus.
3. Have the authorized operator capture new images of the active graphical
   session, not a headless substitute. Do not log out, switch sessions, or start
   a second compositor for capture. If GNOME is active on the tower, leave the
   physical Hyprland comparison pending. Label VM images as guest evidence, not
   tower or GPU validation. Record host, source revision, active
   generation, capture time, resolution, scale, and scenario for each image. If
   access, session state, or permissions prevent capture, leave it unverified.
4. Open the actual images. Compare hierarchy, alignment, density, focus cues,
   contrast, legibility, clipping, and app discovery. Report defects by image and
   scene. Check interaction separately: a still image cannot prove focus changes,
   launch/reset behavior, or notification handling. Recapture changed scenes
   after corrections; report built, active, exercised and visually reviewed
   separately.
5. Keep screenshots private under ignored `.agents-state/`. Include no credentials,
   endpoints, private titles, messages, or open work. Do not upload screenshots
   by default. Capture does not authorize unlocking a session, bypassing native
   consent, creating a public listener, or changing the other host.
6. After Mac translation and separately authorized physical-host activation,
   capture equivalent scenes from both active physical hosts.
   Compare perceived size rather than raw pixels and record accepted macOS
   exceptions, including native Notification Center/Focus, menu reveal, Dock,
   notch and fullscreen. Keep SIP and native accessibility. One platform's
   capture does not establish parity.

## Document the deployed capture path

For the implementation, verify private transport, host identity, graphical-session selection, permission prompts and image transfer in both directions. Use platform-supported permissions and keep SIP. No remote desktop product, public listener or continuous capture is required. Add the actual commands and prerequisites to this skill only after testing them on both hosts. Test locked or unavailable sessions and failed transfers so an old or blank image cannot count as new evidence.
