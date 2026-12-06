-- Shared probe: does this project have a native TypeScript 7+ `tsc`?
-- plugins/tsc-lsp.lua attaches only when true, plugins/typescript-tools.lua only when false.
local M = {}

local NATIVE_MAJOR = 7
local probe_cache = {} -- tsc path -> boolean, so each binary is probed once per session

--- Local `node_modules/.bin/tsc` of the project, else a global `tsc`. nil if neither exists.
---@param root string|nil
---@return string|nil
function M.tsc_bin(root)
  local local_bin = root and root .. "/node_modules/.bin/tsc"
  if local_bin and vim.fn.executable(local_bin) == 1 then
    return local_bin
  end
  local global_bin = vim.fn.exepath("tsc")
  return global_bin ~= "" and global_bin or nil
end

---@param root string|nil
---@return boolean
function M.is_native(root)
  local bin = M.tsc_bin(root)
  if not bin then
    return false
  end
  if probe_cache[bin] == nil then
    local result = vim.system({ bin, "--version" }, { text = true }):wait(5000)
    local major = tonumber((result.stdout or ""):match("Version (%d+)"))
    probe_cache[bin] = major ~= nil and major >= NATIVE_MAJOR
  end
  return probe_cache[bin]
end

return M
