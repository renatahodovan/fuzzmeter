local MAXN = 2500
local EPS  = 1e-8
local FAC = {}           -- list of facets
local pts = {}           -- points assigned to each facet
local TIME = 0
local e   = { {}, {} }   -- horizon edges: e[1][ptid], e[2][ptid]
local vistime = {}       -- per‐point visit timestamp
local queue = {}         -- facet queue
local resfnew, resfdel, respt = {}, {}, {}  -- temp lists
for k = 1,2 do
  e[k] = {}
  for i = 1, MAXN do
    e[k][i] = { netid = 0, facetid = 0 }
  end
end
for i = 1, MAXN do vistime[i] = 0 end
local Vect = {}
Vect.__index = Vect
function Vect.new(x,y,z,id)
  return setmetatable({ x=x, y=y, z=z, id=id }, Vect)
end
function Vect:sub(o)
  return Vect.new(self.x-o.x, self.y-o.y, self.z-o.z, 0)
end
function Vect:cross(o)
  return Vect.new(
    self.y*o.z - self.z*o.y,
    self.z*o.x - self.x*o.z,
    self.x*o.y - self.y*o.x,
    0
  )
end
function Vect:dot(o)
  return self.x*o.x + self.y*o.y + self.z*o.z
end
function Vect:mag()
  return math.sqrt(self.x*self.x + self.y*self.y + self.z*self.z)
end
function Vect:eq(o)
  local function eq(a,b) return math.abs(a-b)<EPS end
  return eq(self.x,o.x) and eq(self.y,o.y) and eq(self.z,o.z)
end
local Line = {}
function Line.new(u,v) return { u=u, v=v } end
local Plane = {}
Plane.__index = Plane
function Plane.new(u,v,w)
  return setmetatable({ u=u, v=v, w=w }, Plane)
end
function Plane:normal()
  return self.v:sub(self.u):cross(self.w:sub(self.u))
end
function Plane:vecAt(i)
  -- i = 1,2,3
  if i==1 then return self.u
  elseif i==2 then return self.v
  else return self.w
  end
end
