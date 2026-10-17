function sort(word)
  local bytes = {word:byte(1, -1)}
  table.sort(bytes)
  return string.char(table.unpack(bytes))
end
local word_sets = {}
