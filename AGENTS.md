This is a dotfiles repo that manages configuration of a macbook via nix-darwin and home manager. Assume that any request is geared towards this repo files, unless stated otherwise.

After each completed task, ensure that you either maintain the agent skills in this codebase with the user preferences and learnings.

Keep durable agent documentation, operational runbooks, mechanism descriptions, and session learnings beside their owning skill under `skills/<skill-name>/references/`, linked from that skill's `SKILL.md`. Update existing skills before creating a new one. Do not scatter these documents under `config/`, the repository root, or top-level `docs/`, and do not duplicate them in runtime configuration folders. Keep the established glossary/ADR layout for domain records; transient research and execution evidence still belong in ignored `.agents-state/`.

Keep research documents under `.agents-state/docs/`, not the repository's top-level `docs/` folder. `.agents-state/` is local agent state and must remain ignored by Git.

This is a public GitHub repository. Before every commit and push, inspect all changes being published, including unrelated changes, for tokens, passwords, API keys, private keys, credential files, token caches, private repository URLs, and other private or sensitive information. Keep credentials and authentication caches outside the repository and Nix store; publish only configuration that refers to them safely. If sensitive information is found, exclude it from publication, report its location without exposing its value, and resolve it before pushing.

Before asking a workstation setup question or recommending a tool or behavior, use `skills/consult-omarchy/SKILL.md` to investigate how Omarchy solves it. Adapt the findings to macOS, NixOS, and accepted user decisions rather than copying the distribution. If a preference remains unresolved after that research, grill the user.

Default to managing everything through nix, even external configuration files, those should be linked by home-manager.

this config IS THE SOURCE OF TRUTH, so enable everything that ensures that home-manager overwrites files and so on.

Do not suggest that the user review plans, skills, documents, code, or other artifacts. Perform the necessary reviews and checks yourself. When the task is complete, report the result without inventing a next action for the user.

After configuration changes, automatically build and activate the nix-darwin/Home Manager configuration so the change is picked up. Use `skills/activate-darwin/SKILL.md` for the native macOS authorization dialog, reload affected apps when safe, and verify the running settings. Building without activation is not completion. Do not ask for activation permission again; this is standing authorization. Respect a cancelled authorization dialog and preserve unsaved work.

When installing an app or changing themes, fonts, wallpaper or terminal appearance, use `skills/configure-app-theme/SKILL.md` and its shared appearance reference. That skill owns the accepted visual identity and native exceptions. Theme configuration is part of installation; an explicit theme choice in the current request takes precedence.

commit and push everything (icluding the unrelated changes in the branch) once a task is finished. When the task is finished and merge to main directly, no need to make PRs

