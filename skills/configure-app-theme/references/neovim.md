# Ghostty and Neovim appearance

Apply [Shared workstation appearance](shared-appearance.md) for the accepted
Shades of Purple target and the session-local light exception. Do not retain
GitHub Dark or revive Cyberdream/scarlet as implicit fallbacks.

Ghostty should be fully opaque (`background-opacity = 1`). Neovim uses the
pinned `necrogoru/shades-of-purple.nvim` port, loaded through its
`:colorscheme shades-of-purple` entry point. The port provides the original
`#2D2B55` editor ground, `#1E1E3F` dark surface and `#FAD000` cursor accent.
`config/nvim/lua/plugins/theme.lua` applies local contrast adjustments on that
scheme's `ColorScheme` event and links the hidden and ignored Snacks path
highlights to `Normal`. The existing Mac Home Manager links are the config
owner; changes to Linux installation and session-local light mode are separate.

Keep lazy.nvim's bootstrap install colorscheme aligned with LazyVim's selected
colorscheme; `habamax` is the bootstrap fallback when the port isn't installed.
For offline artifact checks, see `config/nvim/tests/shades-of-purple.lua`. It
runs the pinned source with a fake highlight API, not a Neovim UI or session.
Use an isolated HOME and `XDG_CONFIG_HOME`/`XDG_DATA_HOME` and provide an extracted
copy of the port at the exact commit from `lua/plugins/theme.lua` as the test's
single argument.

After an authorized activation, install the declared plugin through lazy.nvim.
Verify `vim.g.colors_name`, the explicit `Normal` background, selection, the
statusline, and the actual Snacks explorer. `:colorscheme shades-of-purple`
reapplies the local highlights once the activated spec's `init` has run. Do
not assume Neovim servers that predate the change have loaded that spec or
plugin. Preserve buffers and sessions; do not restart persistent Neovim servers
just to apply appearance.

Validate Ghostty with `ghostty +validate-config`; inspect its effective theme
and opacity with `ghostty +show-config`. Reload its configuration without
quitting the app when authorized. A successful CLI check proves config parsing,
not that an existing GUI window has reloaded.

Palette reference: [Ahmad Awais's original theme](https://github.com/ahmadawais/shades-of-purple-vscode/blob/e8eb49f33e5db05ceba6677367b33ddb27ad821c/themes/shades-of-purple-color-theme.json).
