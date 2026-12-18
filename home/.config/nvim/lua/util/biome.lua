local M = {}

local cache = {}

-- Mason puts its own biome first on PATH, and its version drifts from the one a
-- repo pins. Biome exits when the config schema version differs from the CLI, so
-- ask mise for the version the project pins and fall back to PATH.
---@param dir string?
---@return string
function M.bin(dir)
  local cwd = dir or vim.fn.getcwd()
  if cache[cwd] then
    return cache[cwd]
  end

  local resolved = "biome"
  if vim.fn.executable("mise") == 1 then
    local result = vim.system({ "mise", "which", "biome" }, { cwd = cwd, text = true }):wait()
    local path = vim.trim(result.stdout or "")
    if result.code == 0 and path ~= "" then
      resolved = path
    end
  end

  cache[cwd] = resolved
  return resolved
end

return M
