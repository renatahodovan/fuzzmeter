x = 2<1 or (2>1 and 'a'); assert(x=='a')
do
  local a; if nil then a=1; else a=2; end;    -- this nil comes as PUSHNIL 2
  assert(a==2)
end
local function F (a)
  assert(debug.getinfo(1, "n").name == 'F')
  return a,2,3
end
a,b = F(1)~=nil; assert(a == true and b == nil);
a,b = F(nil)==nil; assert(a == true and b == nil)
_ENV.GLOB1 = math.random(0, 1)
local basiccases = {
  {"nil", nil},
  {"false", false},
  {"true", true},
  {"10", 10},
  {"(0==_ENV.GLOB1)", 0 == _ENV.GLOB1},
}
local prog
