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

Treat references such as Fish or Warp as requests for concrete behavior. Separate suggestions, completion menus, history search, and modal editing from terminal-owned features such as command blocks or built-in AI. Ask about material differences rather than promising equivalence from a plugin list.

## Report evidence

Cite the inspected upstream revision and relevant files in the research record or decision ticket. Label proposals as proposals. Verify compatibility before calling a solution portable. Keep source snapshots and session findings outside this durable policy.
