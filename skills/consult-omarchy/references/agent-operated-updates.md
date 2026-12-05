# Agent-operated update policy

This policy defines the intended workstation workflow. Inspect the repository and installed commands before using it as a runbook. Planning requirements do not prove that `sysupdate`, its reminder or its agent integration exists.

## Update the selected machine

The user requests configuration outcomes through agents. The user can also invoke `sysupdate` on either machine to request a complete local update.

The command must bring in the latest shared Git changes, run `nix flake update`, verify the result and activate the selected machine. Dependency updates belong in the shared lock file and repository, not a private per-machine version list. Publish integrated changes only after the applicable checks and the repository's sensitive-information review. A published commit is not evidence that either machine has activated it.

Use the owning system's activation workflow. Integrated Home Manager changes belong to that system activation rather than a second independent switch. Preserve macOS native authorization and respect cancellation. Reload applications only when safe. Leave reboots, session termination and interruptions of unsaved work pending unless the user authorized that interruption.

Updating one machine must not activate the other. Report source, dependency, build and activation results separately when they differ. Check the shared definitions for both platforms and verify runtime behavior on the affected machine. State missing build access or runtime evidence instead of reporting an untested target as successful.

## Resolve conflicts through an agent

When Git integration conflicts, launch an agent to resolve and integrate the changes before activation. Preserve the user's local work. Resolve against feature ownership and accepted intent, not whichever side is easier to keep. Do not discard changes with a hard reset, force-push over concurrent work or commit credentials.

Keep the agent provider, configured model and effort unchanged unless the user selects different settings. The implementation must use the installed agent's verified launch and completion protocol. An unavailable agent, unresolved product choice or failed verification stops the update with a specific error. It must not continue with conflict markers or report success after an uncertain launch.

## Notify without installing

Follow Omarchy's separation between update detection and installation. Check at session startup, every six hours and when internet connectivity returns. Show a pending-update indicator that lets the user invoke `sysupdate`. Keep the indicator's placement and appearance with the desktop presentation decision; this policy does not choose a bar or notification system.

Detection must account for shared repository changes and available dependency updates, including when the remote lock file has not changed. Checks may refresh discovery metadata, but must not modify the working configuration or its lock file, publish changes, activate software or launch a conflict-resolution agent. Network failure is an unknown result, not proof that the machine is current. Implement bounded checks without overlapping work or repetitive notifications.

The user chose this pending-update behavior instead of a weekly elapsed-time reminder. Periodic checks do not authorize periodic installation.

### One-shot detector

`python3 config/sysupdate/detect.py --repo <checkout>` is the detection-only entry point (Python 3, Git and Nix with flakes enabled). It emits one JSON object with independent `git` and `dependencies` results: `available`, `current`, or `unknown` with a non-sensitive reason. Consumers must not clear the last confirmed pending state on `unknown`. A concurrent check returns `unknown` with `check-in-progress`; it does not queue another probe.

The Git probe compares the public `origin` main tip against local `HEAD` without fetching into the checkout. The dependency probe uses the committed `flake.nix` and `flake.lock` from that same `HEAD`, not uncommitted edits. This dotfiles flake resolves its inputs without a checkout copy. Nix writes its candidate lock and uses a fresh discovery cache in a temporary directory, so an input refresh without network verification cannot reuse stale discovery metadata. `current` refers only to the queried sources, not the running system. This entry point neither installs nor schedules checks.

## Stop on failure

If an update fails, stop and retain enough non-sensitive error context for a later agent repair requested by the user. Do not add automatic rollback, coordinated rollback across machines, or a bespoke recovery subsystem. This does not require disabling Nix's existing generations or deleting recovery information.

A successful command must reflect the actual activation result. Distinguish an update that failed, one awaiting native authorization and one whose reboot-dependent changes remain pending.
