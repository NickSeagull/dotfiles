# Discord appearance

On the tower, select `config/vesktop/` through the NixOS-integrated Home Manager profile in `hosts/uttunul/home.nix`.
Vesktop is the agreed Discord client there. Leave its account, login, and
native appearance settings app-owned. Do not copy tokens or inject styling
into Discord content. Keep a working client on the Mac until its separate
Vesktop cutover is verified.

Historical reference for the official Discord client. The shared workstation
plan chooses Vesktop instead; inspect that client's supported settings without
assuming Discord's subscription or customization limits transfer unchanged.
Use [Shared workstation appearance](shared-appearance.md) for target colors.

Discord owns its appearance through account settings. Its official desktop
controls are under User Settings > Appearance. Choose Dark for the fixed dark
preference when a signed-in session is available. Custom colors require Nitro;
the editor accepts hex colors and a dark base, but is not a complete theme
export. Verify the supported colors before claiming a palette match.

On a fresh installation, finish installation and launch verification even if
sign-in prevents access to Appearance. Report the theme limitation. Keep login
state, tokens, and Electron profile data mutable and outside the repository and
Nix store. Manage only documented settings; an app installation does not authorize
adding a modified client or purchasing Nitro.

Source: [Discord's appearance documentation](https://support.discord.com/hc/en-us/articles/207260127-How-to-Change-Discord-Color-Themes-and-Customize-Appearance-Settings)
(checked 2026-10-22).
