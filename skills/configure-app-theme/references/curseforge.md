# CurseForge on the tower

`config/curseforge/` owns the vendor Linux AppImage, its fixed-output hash, and the GNOME launcher. `hosts/uttunul/apps.nix` selects it in `homeConfigurations."nick@uttunul"`. Do not import it on the Mac. The tower's existing GNOME system remains independent: activate this standalone Home Manager output, not `nixosConfigurations.uttunul`. If the integrated system takes ownership later, migrate the app profile into it once rather than running two owners. The desktop entry and icon are declarative; game data, accounts, and application appearance settings stay app-owned.

## Build and verify

1. On the tower, compare `nixos-version --json` (`nixpkgsRevision`) with the pinned `nixpkgs-tower` revision. The AppImage wrapper loads host graphics drivers. A wrapper with older glibc can start Electron but fail to load the system Mesa driver. Match the appropriate Nixpkgs and Home Manager release; do not work around the mismatch by disabling sandboxing or GPU access.
2. From the intended source, build with `nix build --no-write-lock-file --out-link hm-result '.#homeConfigurations."nick@uttunul".activationPackage'`. Run that exact generation's `activate` as `nick`. Compare `/run/current-system` before and after; it must not change in an app-only deployment.
3. Check `~/.local/share/applications/curseforge.desktop` and its executable and icon paths. A launch from the desktop session or an isolated smoke test using the graphical user manager verifies more than an executable check. Use a disposable XDG configuration and Chromium profile for the smoke test; keep the user's launcher data and running sessions intact. Check for loader errors. A process smoke test does not prove a rendered window, account login, or a Minecraft launch.
