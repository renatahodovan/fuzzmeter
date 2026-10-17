local function hsvToRGB(h, s, v)
    -- If saturation is 0 or less, the colour is a shade of gray
    if s <= 0 then
        return v, v, v
    end

    -- Scale hue to 0-6 range for sector calculation
    h = h * 6
    local c = v * s  -- Chroma
    local x = (1 - math.abs((h%2) - 1)) * c  -- Secondary value
    local m, r, g, b = (v - c), 0, 0, 0  -- Base offset and initial RGB values

    -- Determine RGB based on the hue sector (0 to 6)
    if h < 1 then
        r, g, b = c, x, 0
    elseif h < 2 then
        r, g, b = x, c, 0
    elseif h < 3 then
        r, g, b = 0, c, x
    elseif h < 4 then
        r, g, b = 0, x, c
    elseif h < 5 then
        r, g, b = x, 0, c
    else
        r, g, b = c, 0, x
    end

    -- Add the base offset (m) to shift the values to the correct brightness
    return r + m, g + m, b + m
end
