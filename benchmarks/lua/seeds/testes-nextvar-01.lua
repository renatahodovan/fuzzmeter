local function countentries (t)
  local e = 0
  for _ in pairs(t) do e = e + 1 end
  return e
end
