local function collectlocals (level)
  local tab = {}
  for i = 1, math.huge do
    local n, v = debug.getlocal(level + 1, i)
    if not (n and string.find(n, "^[a-zA-Z0-9_]+$") or
            n == "(vararg table)") then
       break   -- consider only real variables
    end
    tab[n] = v
  end
  return tab
end
local X = nil
