# Plan installation and remote availability

Separate the user's access requirements from installer mechanics. Record accepted choices in the decision ticket. Keep source snapshots and run evidence outside this policy.

## Bootstrap and secrets

Verify the initial network path, installer authentication, and transition to the final private network. Keep the bootstrap path until a new connection through the final path succeeds. Verify SSH host identity when switching from installer to installed system.

A macOS controller does not establish that it can build Linux artifacts. Verify where the initial installer and target system can each be built. Treat builder selection, exact hardware detection, and supported command flags as execution discovery rather than questions for the user.

Require authorization of the exact target disk by stable identifier, model, and capacity before destructive phases. Preserve personal files and access. Only public client keys belong in the installer definition. Runtime authentication state stays outside Git, images, and the Nix store.

For the existing `uttunul` installation, follow the [tower adoption runbook](tower-adoption.md), not the installer bootstrap path. Preserve NetworkManager and the source-restricted LAN SSH rule using private runtime data outside Git and the Nix store. Keep `PasswordAuthentication = true` and `PermitRootLogin = "no"` for adoption; do not enable Tailscale or widen TCP port 22 as a substitute. Verify a fresh SSH connection before considering access preserved.

## Boot, sleep, and wake

Distinguish network availability from graphical login. System network and SSH services can be available before a desktop session starts. Ordinary SSH over Tailscale does not require the separate Tailscale SSH server feature.

Distinguish screen locking, suspension, shutdown, and complete power loss. A sleeping target cannot receive a request through its own Tailscale client. For Wake-on-LAN, verify an awake sender on a suitable local network and reach that sender through Tailscale. Reuse an existing homeserver when selected. A successful packet send proves neither wake nor SSH availability.

Verify the Ethernet interface, firmware settings, supported power states, persistent Nix configuration, and actual suspend/resume behavior. Test the GPU and desktop after resume as well as network access. Successful wake from suspension does not prove wake from shutdown. Do not promise wake without power.

Keep suspension triggers explicit. A user choice of manual suspension does not authorize an idle timer. Preserve unsaved work and obtain the agreed interruption authorization for reboot and sleep tests. A user-requested wake action is not automatic failure recovery or rollback.

## External wake services

When the user chooses to deploy a wake service separately, record that prerequisite without claiming deployment or taking over the homeserver. Verify its real endpoint and authentication during integration. Use supported interfaces rather than inventing commands or relying on an internal Tailscale API.

For containerized senders, verify access to the target LAN. Host networking can expose a web listener beyond Tailscale, so check the actual bind address and firewall. Keep the service private and authenticated. A wake-only requirement does not authorize scheduled wake, remote shutdown commands, or a new recovery controller.

Review node-key expiry for unattended access as an explicit per-device choice. Do not change the whole tailnet or add device tags merely to avoid expiry. Verify access after reboot and wake, from outside the home network, before declaring the route complete.
