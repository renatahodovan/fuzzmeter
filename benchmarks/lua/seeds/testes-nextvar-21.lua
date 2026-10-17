local function foo (e,i)
  assert(e == a)
  if i <= 10 then return i+1, i+2 end
end
local function foo1 (e,i)
  i = i + 1
  assert(e == a)
  if i <= e.n then return i,a[i] end
end
