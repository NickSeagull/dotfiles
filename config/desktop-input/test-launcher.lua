-- Run with the configured Lua as arg[1] and the exact launcher command as arg[2].
local bindings, events = {}, {}
local mode, fails = "typing", false
local function dispatcher(_, name)
  return function(value) return { name = name, value = value } end
end
hl = {
  config = function(settings) assert(settings.input.follow_mouse == 0) end,
  monitor = function() end,
  bind = function(key, callback, options)
    bindings[mode .. ":" .. key] = { callback, options }
  end,
  define_submap = function(name, config) mode = name; config(); mode = "typing" end,
  dispatch = function(command)
    assert(command.name == "submap" and command.value == "reset")
    table.insert(events, "reset")
  end,
  exec_cmd = function(command)
    assert(command == assert(arg[2]))
    table.insert(events, "exec")
    if fails then error("synthetic exec failure") end
  end,
}
hl.dsp = setmetatable({ window = setmetatable({}, { __index = dispatcher }), workspace = setmetatable({}, { __index = dispatcher }) }, { __index = dispatcher })

dofile(assert(arg[1]))
for _, name in ipairs({ "typing", "desktop", "resize", "move", "send", "monitor", "workspace" }) do
  events = {}
  bindings[name .. ":ALT + space"][1]()
  assert(table.concat(events, ",") == "reset,exec", name)
  local recovery = bindings[name .. ":ALT + SHIFT + Escape"][1]
  assert(recovery.name == "submap" and recovery.value == "reset", name)
  if name ~= "typing" then
    local escape = bindings[name .. ":Escape"][1]
    local catchall = bindings[name .. ":catchall"]
    assert(escape.name == "submap" and escape.value == "reset", name)
    assert(catchall[1].name == "no_op" and catchall[2].ignore_mods, name)
  end
end
assert(not bindings["typing:Escape"] and not bindings["typing:catchall"])
events, fails = {}, true
assert(not pcall(bindings["resize:ALT + space"][1]))
assert(table.concat(events, ",") == "reset,exec", "a failed launch must still reset the mode")
print("Aplicaciones: comando, reset en todos los modos y recuperación verificados")
