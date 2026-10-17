local function pick(t)
  local i = math.ceil(math.random() * #t)
  return t[i]
end
local n_prevs = tonumber(arg[1]) or 2
local n_words = tonumber(arg[2]) or 8
local dict, wordset = {}, {}
