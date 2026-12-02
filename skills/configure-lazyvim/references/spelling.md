# Multilingual spelling

The user writes English, Spanish and Russian in the same documents. Keep all
three languages accepted together rather than disabling spelling highlights.

`config/nvim/lua/config/options.lua` sets `spelllang`. Home Manager in
`hosts/corthan/home.nix` force-links checksummed upstream Vim UTF-8 Spanish and
Russian dictionaries under `nvim/spell/`. Homebrew Neovim supplies English.
This avoids interactive dictionary downloads and keeps dictionaries Nix-owned.

After activation, open a Markdown buffer, enable spelling for the check and
verify `vim.fn.spellbadword()` accepts `hello`, `español`, `mañana`, `привет`
and `русский` but flags nonsense such as `zzzxqqq`. Confirm `spelllang` includes
all three languages. Preserve LazyVim's existing filetype-specific spell enablement.
Existing Neovim servers can receive the updated global and buffer-local
`spelllang` through RPC without restarting or losing unsaved buffers.
