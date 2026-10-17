string.tacnoc = function(str) -- 'inverse' of table.concat
  local arr={}
  for ch in str:gmatch(".") do arr[#arr+1]=ch end
  return arr
end
local function deranged(s1, s2)
  if s1==s2 then return false end
  local t1, t2 = s1:tacnoc(), s2:tacnoc()
  for i,v in ipairs(t1) do if t2[i]==v then return false end end
  return true
end
local dict = {}
local f = io.open("unixdict.txt", "r")
