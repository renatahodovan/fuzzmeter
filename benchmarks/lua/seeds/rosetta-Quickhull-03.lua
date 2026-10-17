local function distPointPlane(v,p)
  local n = p:normal()
  return (v:sub(p.u):dot(n)) / n:mag()
end
local function distPointLine(v,l)
  local d = v:sub(l.u):mag()
  if d==0 then return 0 end
  return l.v:sub(l.u):cross(v:sub(l.u)):mag() / l.v:sub(l.u):mag()
end
local function distPointPoint(a,b)
  return a:sub(b):mag()
end
local function isAbove(v,p)
  return gtr(v:sub(p.u):dot(p:normal()), 0)
end
