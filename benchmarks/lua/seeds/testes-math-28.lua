      print("testing 'math.random'")
local random, max, min = math.random, math.max, math.min
local function testnear (val, ref, tol)
  return (math.abs(val - ref) < ref * tol)
end
