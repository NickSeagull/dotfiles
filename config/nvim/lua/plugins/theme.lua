local colorscheme = "shades-of-purple"

return {
  {
    "necrogoru/shades-of-purple.nvim",
    commit = "d403d33f14b0233f9ccc5371668cfea7ed125ce4",
    lazy = false,
    priority = 1000,
    init = function()
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("ShadesOfPurpleHighlights", { clear = true }),
        pattern = colorscheme,
        callback = function()
          local c = require("shades-of-purple.colors")
          local highlights = {
            SnacksPickerPathIgnored = { link = "Normal" },
            SnacksPickerPathHidden = { link = "Normal" },
            Visual = { fg = c.bg_dark, bg = c.purple },
            VisualNOS = { link = "Visual" },
            PmenuSel = { link = "Visual" },
            Comment = { fg = c.purple_lighter, italic = true },
            ["@comment"] = { link = "Comment" },
            ["@comment.documentation"] = { link = "Comment" },
            SpecialComment = { link = "Comment" },
            -- The port's original red is too dim for text on the editor ground.
            DiagnosticError = { fg = c.red_light },
            DiagnosticVirtualTextError = { link = "DiagnosticError" },
            ErrorMsg = { link = "DiagnosticError" },
            Error = { fg = c.red_light, underline = true },
            DiffDelete = { fg = c.red_light, bg = "#3a1a1a" },
            DiffText = { fg = c.yellow, bg = "#3a3a1a", bold = true },
          }
          for group, attrs in pairs(highlights) do
            vim.api.nvim_set_hl(0, group, attrs)
          end
        end,
      })
    end,
  },
  { "LazyVim/LazyVim", opts = { colorscheme = colorscheme } },
}
