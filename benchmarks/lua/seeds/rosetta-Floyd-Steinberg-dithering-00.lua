local function colourDifference(colour1, colour2)
    local rDiff = colour2[1] - colour1[1]
    local gDiff = colour2[2] - colour1[2]
    local bDiff = colour2[3] - colour1[3]

    return rDiff * rDiff + gDiff * gDiff + bDiff * bDiff
end
local function closestColour(colour, palette)
    local closest = palette[1]  -- Initialise with first palette color
    for _, n in ipairs(palette) do
        if colourDifference(colour, n) < colourDifference(colour, closest) then
            closest = n
        end
    end
    return closest
end
local function clamp(value)
    return math.max(0, math.min(1, value))
end
local image, dithered
local current = 1
