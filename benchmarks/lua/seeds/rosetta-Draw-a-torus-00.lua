local function round(num, places)
    local mult = 10 ^ (places or 0)
    return math.floor(num*mult+0.5)/mult
end
local width, height = 800, 600
local outerRadius, innerRadius = 150, 60
local rotA, rotB = 0.5, 0.5
local sinA = math.sin(rotA)
local cosA = math.cos(rotA)
