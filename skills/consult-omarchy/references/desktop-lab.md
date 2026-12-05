# Trial Hyprland in the local desktop lab

The supervisor owns the VM runtime. Use `hosts/desktop-lab/` for the thin
`aarch64-linux` NixOS host, using the existing Linux pins and importing the same
shared desktop feature modules as the tower candidate, with Ghostty, Zsh and
Herdr. Keep account, storage, display and login choices local to the lab host.
Exclude tower-only and x86-only apps, personal data and actual credentials.
This lab workflow does not modify either physical host; use the separate
[tower adoption runbook](tower-adoption.md) for authorized tower activation.

## Launcher

Use the tested Nix CLI below. Choose a private mutable state directory outside
the repository or under ignored `.agents-state/`, with a short absolute path
for macOS Unix sockets. Keep disks, firmware variables and captures private.
The launcher does not adopt VMs started by hand. Before running the commands,
resolve `state` to the chosen state directory, `iso` to the official ARM ISO path,
and `official_sha256` to the published SHA-256 for that ISO.

```sh
nix run .#desktop-lab -- start --state-dir "$state" --iso "$iso" --sha256 "$official_sha256"
nix run .#desktop-lab -- status --state-dir "$state"
nix run .#desktop-lab -- capture --state-dir "$state" --output "$scene_png"
nix run .#desktop-lab -- stop --state-dir "$state"
```

Use a new `.png` or `.ppm` path for each capture. `stop` only requests ACPI
shutdown; wait for QEMU to exit before restarting with `start --state-dir
"$state"` (omit the ISO after installation). If sockets or a PID file remain,
inspect the state before restarting; the launcher will not delete them or kill
a process. Add `--ssh-port PORT` to each `start` that needs SSH; it forwards from host
loopback to guest SSH and is not carried over to a later start. The launcher
provisions no credentials; keep those outside the repository and Nix store.

## Prepare and exercise the guest

1. Use the project's Nix-pinned ARM QEMU launcher with native HVF acceleration
   and a guest-only VirtIO
   GPU/Cocoa display. The initial sizing is 6 vCPU, 8 GiB RAM and an exclusive
   sparse 48 GiB VirtIO qcow2 disk.
2. Verify the official ARM NixOS ISO checksum before boot. Before installation,
   match the guest disk's serial and size to the newly created virtual disk;
   stop on a mismatch. Do not attach physical disks, pass through USB, share
   home or clipboard, or bridge the network. Use outbound NAT. If bootstrap SSH
   is needed, bind forwarding to loopback only, use a dedicated lab key outside
   the repository and Nix store, and verify the host fingerprint by serial console.
   Do not change host SSH or network services.
3. Evaluate the shared modules for the lab and tower separately. Build and
   activate the guest candidate in the lab. Inspect the active guest
   generation every time and confirm it matches the build under test. The lab
   uses the native `start-hyprland` entry point; do not suppress its warning
   or change the physical GPU to work around guest rendering limits. With a synthetic
   account and no user data, lock, logout, reboot and test autologin only inside
   the VM; do not
   propagate lab-only login settings or intrusive tests to physical sessions.
   Diagnose renderer failures in the guest, not by changing physical hardware.
4. Exercise the launcher and both terminal paths, native modes and recovery,
   bar, help, notifications and session controls with synthetic fixtures. Keep
   image review separate from interaction checks. Use private QMP over a Unix
   socket to capture the guest display with `screendump`, never the Mac screen.
   Follow [the visual procedure](../../verify-workstation-appearance/SKILL.md)
   for fresh scenes, metadata, official references and privacy. Keep evidence in
   ignored `.agents-state/` and VM state in the chosen private directory. Do not
   record credentials, private endpoints or instance identifiers in durable docs.

Record generations and evidence in ignored `.agents-state/`, not in the skill.
Report bootstrap, build, active guest, runtime checks and visual review separately.
The supervisor assesses the live guest checks and two independent visual reviews;
visual readiness is not user acceptance or proof of physical input, physical GPU
behavior, or parity on the tower or Mac. AeroSpace translation remains subsequent work.
