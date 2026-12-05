-- Run with LuaJIT, an isolated HOME, the candidate config as XDG_CONFIG_HOME/nvim,
-- and the extracted port at the commit pinned in theme.lua as arg[1].
local config = assert(os.getenv("XDG_CONFIG_HOME")) .. "/nvim"
local plugin = assert(arg[1], "pass the extracted port directory")
package.path = plugin .. "/lua/?.lua;" .. plugin .. "/lua/?/init.lua;" .. package.path

local groups, events, bootstrap = {}, {}
local data, state = assert(os.getenv("XDG_DATA_HOME")), assert(os.getenv("XDG_STATE_HOME"))
package.loaded.lazy = { setup = function(opts) bootstrap = opts end }
vim = {
  g = {}, o = {},
  opt = { rtp = { prepend = function(_, p) assert(p == data .. "/nvim/lazy/lazy.nvim") end } },
  uv = { fs_stat = function() return true end }, -- Do not clone lazy.nvim in this artifact test.
  fn = {
    stdpath = function(kind) return assert(({ data = data, state = state })[kind]) .. "/nvim" end,
    exists = function() return 0 end,
  },
  cmd = function(cmd)
    assert(cmd == "hi clear" or cmd == "syntax reset")
    if cmd == "hi clear" then groups = {} end
  end,
  api = {
    nvim_create_augroup = function(name, opts)
      assert(opts.clear)
      events[name] = nil
      return name
    end,
    nvim_create_autocmd = function(event, opts)
      assert(event == "ColorScheme")
      events[opts.group] = opts
    end,
    nvim_set_hl = function(namespace, group, attrs)
      assert(namespace == 0)
      groups[group] = attrs
    end,
  },
}

dofile(config .. "/lua/config/lazy.lua")
local specs = dofile(config .. "/lua/plugins/theme.lua")
local spec, selected = specs[1], specs[2].opts.colorscheme
assert(spec[1] == "necrogoru/shades-of-purple.nvim" and #spec.commit == 40)
assert(bootstrap.install.colorscheme[1] == selected and bootstrap.install.colorscheme[2] == "habamax")
assert(bootstrap.lockfile == state .. "/nvim/lazy-lock.json")
spec.init()
spec.init()

local function color_event(name)
  for _, event in pairs(events) do
    if event.pattern == name then event.callback() end
  end
end
color_event("habamax")
assert(next(groups) == nil, "local overrides must not affect the bootstrap fallback")
dofile(plugin .. "/colors/" .. selected .. ".lua")
assert(vim.g.colors_name == selected and vim.o.termguicolors)
color_event(selected)

local function group(name)
  local attrs = assert(groups[name], name)
  return attrs.link and group(attrs.link) or attrs
end
local function luminance(hex)
  local function channel(i)
    local c = tonumber(hex:sub(i, i + 1), 16) / 255
    return c <= 0.04045 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4
  end
  return 0.2126 * channel(2) + 0.7152 * channel(4) + 0.0722 * channel(6)
end
local function readable(name)
  local attrs, normal = group(name), group("Normal")
  local a, b = luminance(attrs.fg or normal.fg), luminance(attrs.bg or normal.bg)
  assert((math.max(a, b) + 0.05) / (math.min(a, b) + 0.05) >= 4.5, name .. " contrast")
end

assert(group("Normal").bg == "#2D2B55" and group("Normal").fg == "#FFFFFF")
assert(group("NormalFloat").bg == "#1E1E3F")
assert(group("Cursor").bg == "#FAD000" and group("Visual").bg == "#B362FF")
assert(group("Search").bg ~= group("Visual").bg)
assert(group("@function").fg == "#FAD000" and group("@keyword").fg == "#FF9D00")
assert(group("@lsp.type.class").fg == "#9EFFFF" and group("String").fg == "#A5FF90")
assert(group("@comment") == group("Comment") and group("Comment").italic)
assert(group("DiagnosticError").fg ~= group("DiagnosticWarn").fg and group("Error").underline)
assert(group("DiffAdd").bg ~= group("DiffChange").bg and group("DiffText").bold)
assert(group("DiffDelete").bg ~= group("DiffChange").bg)
assert(group("SnacksPickerPathIgnored") == group("Normal"))
assert(group("SnacksPickerPathHidden") == group("Normal"))
for _, name in ipairs({ "Normal", "NormalFloat", "Visual", "PmenuSel", "@comment", "DiagnosticError",
  "DiagnosticVirtualTextError", "DiagnosticWarn", "DiffAdd", "DiffChange", "DiffDelete", "DiffText" }) do
  readable(name)
end

-- A second colorscheme load clears highlights; the same event reapplies them.
dofile(plugin .. "/colors/" .. selected .. ".lua")
assert(groups.SnacksPickerPathIgnored == nil)
color_event(selected)
assert(group("SnacksPickerPathIgnored") == group("Normal") and group("DiffText").bold)
print("Shades of Purple: bootstrap, pinned port, contrast and colorscheme reload passed")
