# Omarchy adaptation policy

Omarchy is the first reference for workstation decisions in this repository. It is not a request to install Omarchy or adopt every default.

## Preserve the target

- Keep Nix and Home Manager as the configuration source of truth. Translate accepted behavior into declarative modules rather than sourcing an external installation.
- Check macOS and NixOS support separately. A Linux-only implementation can inform a shared interaction without becoming a shared dependency.
- Preserve explicit user choices over upstream defaults, including shell, editor, themes, agent permissions, and excluded tools. Research is not authorization to reopen settled decisions.
- Keep planning separate from implementation. Documentation changes do not authorize package installation or activation.

## Compare behavior

For each candidate, identify its actual command, interaction, dependencies, and platform assumptions. Favor the user's requested modern CLI experience, including Rust tools where suitable, over retaining traditional utilities by habit. A tool's implementation language alone does not establish suitability.

Distinguish interactive conveniences from automation. Replacing an interactive command with an alias does not require changing scripts or non-interactive agent commands. Check flags, output, shell integration, and escape routes to the original command before proposing an alias.

When the user rejects a tool as bloated, separate feature scope, interface complexity, resource use, and background processes. A minimal interface or a Rust implementation does not prove low resource use. If the user explicitly chooses a custom application after considering reuse, preserve that choice and its repository boundary; reuse libraries without restarting the rejected product search.

Treat references such as Fish or Warp as requests for concrete behavior. Separate suggestions, completion menus, history search, and modal editing from terminal-owned features such as command blocks or built-in AI. Prefer existing plugins and their documented integration over a custom widget framework. Ask about material differences rather than promising equivalence from a plugin list.

When the user chooses an integration's standard context behavior, inspect and preserve that behavior rather than adding a bespoke context restriction or assuming it reads all terminal data. Describe the data it actually sends. A natural-language command generator that returns editable text is distinct from an agent that executes tools. Preserve the requested edit-before-execution workflow independently of the coding agents' permission policy.

For speech tools, separate dictation into the focused field from meeting capture of microphone and system audio. Verify both platform implementations and declarative packaging independently. A multilingual model's language list does not prove reliable language switching within one utterance; retain mixed-language samples as an execution check. When the user accepts application defaults for retention, preserve those defaults rather than inventing cleanup services or privacy limits. Keep optional capabilities separate from requirements that block migration.

## Report evidence

Cite the inspected upstream revision and relevant files in the research record or decision ticket. Label proposals as proposals. Verify compatibility before calling a solution portable. Keep source snapshots and session findings outside this durable policy.
