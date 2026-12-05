-- Run with the generated Lua as arg[1] and the exact Herdr command as arg[2].
local callbacks, bindings, events = {}, {}, {}
local windows, mode, now, launch_fails = {}, "typing", 100, false
os.time = function() return now end
hl = {
  config = function() end,
  monitor = function() end,
  on = function(event, callback) callbacks[event] = callback end,
  bind = function(key, callback) bindings[mode .. ":" .. key] = callback end,
  define_submap = function(name, config) mode = name; config(); mode = "typing" end,
  get_windows = function(query)
    assert(query.class == "com.mitchellh.ghostty.herdr")
    assert(events[#events] == "submap:reset", "reset before looking for a window")
    return windows
  end,
  dispatch = function(command) table.insert(events, command) end,
  exec_cmd = function(command)
    assert(command == assert(arg[2]), "unexpected Herdr command")
    table.insert(events, "exec")
    if launch_fails then error("synthetic exec failure", 0) end
  end,
}
local function dispatcher(_, name)
  return function(value)
    if name == "focus" and value.window then return "focus:" .. value.window end
    return name .. ":" .. tostring(value)
  end
end
hl.dsp = setmetatable({ window = setmetatable({}, { __index = dispatcher }), workspace = setmetatable({}, { __index = dispatcher }) }, { __index = dispatcher })

local function expect(action, expected)
  events = {}
  local ok, err = pcall(action)
  if launch_fails then
    assert(not ok and err == "synthetic exec failure", tostring(err))
  else
    assert(ok, tostring(err))
  end
  assert(table.concat(events, ",") == expected, table.concat(events, ","))
end

dofile(assert(arg[1]))
if callbacks["hyprland.start"] then callbacks["hyprland.start"]() end
assert(#events == 0, "an empty session must not open Herdr")
expect(workstation_show_herdr, "submap:reset,exec")
local chord = "ALT + SHIFT + space"
local modes = { "typing", "desktop", "resize", "move", "send", "monitor", "workspace" }
for _, name in ipairs(modes) do
  expect(bindings[name .. ":" .. chord], "submap:reset")
end
windows = { { mapped = false, address = "0x10" }, { mapped = true, address = "0x17" } }
for _, name in ipairs(modes) do
  expect(bindings[name .. ":" .. chord], "submap:reset,focus:address:0x17")
end
expect(workstation_show_herdr, "submap:reset,focus:address:0x17")
windows[2] = nil
now = 102
expect(workstation_show_herdr, "submap:reset")
now = 103
launch_fails = true
expect(workstation_show_herdr, "submap:reset,exec")
launch_fails = false
expect(bindings["typing:" .. chord], "submap:reset")
now = 106
expect(bindings["typing:" .. chord], "submap:reset,exec")
print("Herdr: sin autoarranque, reset, IPC, foco, fallo y reintento verificados")
