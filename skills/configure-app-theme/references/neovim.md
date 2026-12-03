# Ghostty and Neovim appearance

Apply [Shared workstation appearance](shared-appearance.md) for the accepted
Shades of Purple target and the session-local light exception. The current
GitHub Dark deployment is historical implementation, not target authority.
Verify actual theme support and palette coverage before migrating; do not retain
GitHub Dark or revive Cyberdream/scarlet as an implicit fallback.

Ghostty should be fully opaque (`background-opacity = 1`). Neovim now uses a
solid theme background (`options.transparent = false`), replacing the earlier
terminal-transparency preference. Keep hidden and ignored Snacks paths readable
by linking their highlight groups to `Normal`.

Home Manager owns both configs. Keep lazy.nvim's bootstrap install colorscheme
aligned with LazyVim's selected colorscheme. When replacing the existing plugin,
verify that lazy.nvim resolves the new plugin's actual setup module rather than
keeping the old plugin's identity.

After activation, install the declared plugin through lazy.nvim and verify
`vim.g.colors_name` matches the selected target and `Normal` has an explicit
background appropriate to this session's dark/light selection.
Refresh existing Neovim servers through RPC, adding the newly installed plugin
to the runtime path and applying the activated theme spec before selecting the
colorscheme. Refresh lualine using the automatic theme, removing any in-memory
scarlet override left by the old spec. Preserve buffers and sessions.

Validate Ghostty with `ghostty +validate-config`; inspect its effective theme
and opacity with `ghostty +show-config`. Reload its configuration without
quitting the app. A successful CLI check proves config parsing, not that an
existing GUI window has reloaded.

Upstream: https://github.com/projekt0n/github-nvim-theme
