# Ghostty and Neovim appearance

Nick explicitly selected GitHub Dark for Ghostty and Neovim, overriding the
standing Cyberdream/scarlet preference for these two apps only. Use Ghostty's
bundled `GitHub Dark` and Neovim's `github_dark` from
`projekt0n/github-nvim-theme`, not the separate Default or Dimmed variants.
Preserve the theme's native colors instead of carrying over scarlet overrides.

Ghostty should be fully opaque (`background-opacity = 1`). Neovim now uses a
solid theme background (`options.transparent = false`), replacing the earlier
terminal-transparency preference. Keep hidden and ignored Snacks paths readable
by linking their highlight groups to `Normal`.

Home Manager owns both configs. Keep lazy.nvim's bootstrap install colorscheme
aligned with LazyVim's selected colorscheme. The GitHub theme plugin needs
`name = "github-theme"` so lazy.nvim resolves its setup module correctly.

After activation, install the declared plugin through lazy.nvim and verify
`vim.g.colors_name == "github_dark"` and an explicit background on `Normal`.
Refresh existing Neovim servers through RPC, adding the newly installed plugin
to the runtime path and applying the activated theme spec before selecting the
colorscheme. Refresh lualine using the automatic theme, removing any in-memory
scarlet override left by the old spec. Preserve buffers and sessions.

Validate Ghostty with `ghostty +validate-config`; inspect its effective theme
and opacity with `ghostty +show-config`. Reload its configuration without
quitting the app. A successful CLI check proves config parsing, not that an
existing GUI window has reloaded.

Upstream: https://github.com/projekt0n/github-nvim-theme
