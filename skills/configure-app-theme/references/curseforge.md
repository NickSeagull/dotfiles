# CurseForge on the tower

`config/curseforge/` owns the vendor Linux AppImage, its fixed-output hash, and the GNOME launcher. `hosts/uttunul/home.nix` selects it in the NixOS-integrated Home Manager profile. Do not import it on the Mac or run a separate Home Manager activation. The desktop entry and icon are declarative; game data, accounts, and application appearance settings stay app-owned.

## Build and verify

1. On the tower, compare `nixos-version --json` (`nixpkgsRevision`) with the pinned `nixpkgs-tower` revision. The AppImage wrapper loads host graphics drivers. A wrapper with older glibc can start Electron but fail to load the system Mesa driver. Match the appropriate Nixpkgs and Home Manager release; do not work around the mismatch by disabling sandboxing or GPU access.
2. Use the [tower adoption runbook](../../consult-omarchy/references/tower-adoption.md) to build, preflight and activate the intended `nixosConfigurations.uttunul` generation. Verify `/run/current-system` matches that generation and `home-manager-nick.service` completed successfully before testing the launcher.
3. Check `~/.local/share/applications/curseforge.desktop` and its executable and icon paths. A launch from the desktop session or an isolated smoke test using the graphical user manager verifies more than an executable check. Use a disposable XDG configuration and Chromium profile for the smoke test; keep the user's launcher data and running sessions intact. Check for loader errors. A process smoke test does not prove a rendered window, account login, or a Minecraft launch.
