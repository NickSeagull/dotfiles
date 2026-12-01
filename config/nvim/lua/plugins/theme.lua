return {
  {
    "projekt0n/github-nvim-theme",
    name = "github-theme",
    lazy = false,
    priority = 1000,
    opts = {
      options = { transparent = false },
      groups = {
        all = {
          SnacksPickerPathIgnored = { link = "Normal" },
          SnacksPickerPathHidden = { link = "Normal" },
        },
      },
    },
  },
  { "LazyVim/LazyVim", opts = { colorscheme = "github_dark" } },
}
