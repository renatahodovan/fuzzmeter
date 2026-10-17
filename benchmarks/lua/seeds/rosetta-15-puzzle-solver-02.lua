local function printpath(path)
  -- note that #path is 1 longer than solution due to root node at path[1]
  -- concatenated result will be correct length since movenames[root.m]==""
  local t = {}
  for i, node in ipairs(path) do
    t[i] = movenames[node.m]
  end
  local pathstr = table_concat(t)
  print("SOLUTION: " .. pathstr .. " (length: " .. #pathstr .. ")")
end
