# Omarchy adaptation policy

Omarchy is the first reference for workstation decisions in this repository. It is not a request to install Omarchy or adopt every default.

## Preserve the target

- Keep Nix and Home Manager as the configuration source of truth. Translate accepted behavior into declarative modules rather than sourcing an external installation.
- Check macOS and NixOS support separately. A Linux-only implementation can inform a shared interaction without becoming a shared dependency.
- Preserve explicit user choices over upstream defaults, including shell, editor, themes, agent permissions, and excluded tools. Research is not authorization to reopen settled decisions.
- Keep planning separate from implementation. Documentation changes do not authorize package installation or activation.

## Design the desktop on Hyprland first

For this rollout, Hyprland is the reference for discoverable apps, orientation,
keyboard and pointer flows, and visible modes. Verify it in the local ARM lab before
translating the common interaction to AeroSpace and SketchyBar. Preserve native
macOS capabilities and security; match the relative placement and interaction
where supported rather than copying platform internals.

Inspect the relevant app search, bar and keyboard paths in a resolved official
Omarchy revision. Transfer discoverability, hierarchy and accessibility; do not
copy Quickshell, its dock, widgets, blur, preload or distribution automation.
Use visible **Aplicaciones** and Fuzzel as a bridge to desktop apps while
retaining the custom Rust launcher for future work.

Before proposing a difference, show the capability limit and check whether an alternative preserves the common interaction. Record unavoidable differences as explicit platform exceptions. Verify the same scenarios on both machines; tool choice or matching colors alone do not prove that the interaction matches.

## Shared configuration and agent operation

Workstation configuration changes are agent-operated: the user describes the desired outcome, and the agent owns source edits, checks and authorized per-machine activation. Keep physical authorization and destructive-operation gates intact; agent-operated does not mean unattended permission to erase disks or bypass macOS consent.

Express shared desktop behavior once in Nix and translate it through small platform-specific functions into each window manager's native configuration. Update the shared intent for common changes and keep genuine platform exceptions explicit. Use the existing Home Manager serializers and service modules instead of adding a runtime controller. Treat generated files as outputs, not independent configuration sources. Unsupported shared actions must produce an explicit incompatibility to resolve, not silently disappear.

Group configuration by workstation feature. Keep each feature's shared intent, platform translations and tests together, with explicit entry points and dependencies. Machine definitions select features and hold identity, hardware and explicit exceptions. Use native module imports and enable options so an application can be selected on one host without changing the other. Put the application's installation, managed configuration and service ownership in its feature; keep unrelated apps out of shared modules. Select desktop features separately from applications so changing the app list never replaces the running desktop. A common configuration does not imply a common activation. Enforce feature boundaries and shared-action coverage with deterministic checks rather than relying only on agent instructions. Prefer native Nix module composition over a custom framework.

Use `desktop-lab` to test the shared desktop without tower-only apps; see the
[local VM runbook](desktop-lab.md). For the authorized adoption of `uttunul`,
follow the [tower adoption runbook](tower-adoption.md): preflight the reviewed
candidate, then activate `nixosConfigurations.uttunul` with native authorization
and verify the actual system. NixOS owns the single integrated Home Manager
profile (`config.home-manager.users.nick`); the `uttunul-apps` check guards its
app boundaries. Retain prior generations for recovery, not a second activator.
Keep GNOME/GDM and the open session. Registering Hyprland does not start it or
authorize a session change. Reboot, logout and suspension are separate from
activation, as in Omarchy's distinction between service and machine restarts;
defer interruptions not authorized for the current work.

Local skills must route requests to the owning feature, explain platform exceptions, and cover verification, updates, activation and failure diagnosis. Update existing owners before adding skills for distinct operations. Keep operational references beside the owning skill. Write instructions against actual implemented commands and paths; planning requirements do not imply those mechanisms already exist. Verify generated configurations for both platforms and runtime behavior on each affected machine, without treating activation on one as activation on both.

For update requests, conflict handling and reminders, apply the [agent-operated update policy](agent-operated-updates.md).

## Compare behavior

For each candidate, identify its actual command, interaction, dependencies, and platform assumptions. Favor the user's requested modern CLI experience, including Rust tools where suitable, over retaining traditional utilities by habit. A tool's implementation language alone does not establish suitability.

Distinguish interactive conveniences from automation. Replacing an interactive command with an alias does not require changing scripts or non-interactive agent commands. Check flags, output, shell integration, and escape routes to the original command before proposing an alias.

When the user rejects a tool as bloated, separate feature scope, interface complexity, resource use, and background processes. A minimal interface or a Rust implementation does not prove low resource use. If the user explicitly chooses a custom application after considering reuse, preserve that choice and its repository boundary; reuse libraries without restarting the rejected product search.

Treat references such as Fish or Warp as requests for concrete behavior. Separate suggestions, completion menus, history search, and modal editing from terminal-owned features such as command blocks or built-in AI. Prefer existing plugins and their documented integration over a custom widget framework. Ask about material differences rather than promising equivalence from a plugin list.

When the user chooses an integration's standard context behavior, inspect and preserve that behavior rather than adding a bespoke context restriction or assuming it reads all terminal data. Describe the data it actually sends. A natural-language command generator that returns editable text is distinct from an agent that executes tools. Preserve the requested edit-before-execution workflow independently of the coding agents' permission policy.

For speech tools, separate dictation into the focused field from meeting capture of microphone and system audio. Verify both platform implementations and declarative packaging independently. A multilingual model's language list does not prove reliable language switching within one utterance; retain mixed-language samples as an execution check. When the user accepts application defaults for retention, preserve those defaults rather than inventing cleanup services or privacy limits. Keep optional capabilities separate from requirements that block migration.

## Report evidence

Cite the inspected upstream revision and relevant files in the research record or decision ticket. Label proposals as proposals. Verify compatibility before calling a solution portable. Keep source snapshots and session findings outside this durable policy.
