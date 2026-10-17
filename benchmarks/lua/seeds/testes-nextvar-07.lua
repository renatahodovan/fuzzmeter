do
  local s1, s2 = math.randomseed()
  print(string.format(
    "testing length for some random tables (seeds 0X%x:%x)", s1, s2))
  local N = 130
  for i = 1, 1e3 do   -- create that many random tables
    local a = table.create(math.random(N))   -- initiate with random size
    for j = 1, math.random(N) do   -- add random number of random entries
      a[math.random(N)] = true
    end
    assert(#a == 0 or a[#a] and not a[#a + 1])
  end
end
do  print("testing attack on table length")
  local t = {}
  local lim = math.floor(math.log(math.maxinteger, 2)) - 1
  for i = lim, 0, -1 do
    t[2^i] = true
  end
  assert(t[1 << lim])
  -- next loop should not take forever
  for i = 1, #t do end
end
local nofind = {}
assert(next{} == next{})
local function find (name)
  local n,v
  while 1 do
    n,v = next(_G, n)
    if not n then return nofind end
    assert(_G[n] ~= undef)
    if n == name then return v end
  end
end
local function find1 (name)
  for n,v in pairs(_G) do
    if n==name then return v end
  end
  return nil  -- not found
end
assert(print==find("print") and print == find1("print"))
assert(_G["print"]==find("print"))
assert(assert==find1("assert"))
assert(nofind==find("return"))
