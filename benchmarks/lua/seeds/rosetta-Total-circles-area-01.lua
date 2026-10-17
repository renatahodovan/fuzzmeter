local function areaScan(precision, c)
    -- For a given circle and horizontal line at height `y`,
    -- compute the x-interval [left, right] where the line intersects the circle.
    -- Returns a table {x = left, y = right}
    -- (note: 'y' here is actually the right x-bound!)
    local function section(c_, y)
        -- Half-width of the chord at height y (using Pythagoras: r^2 = dx^2 + dy^2)
        local dr = math.sqrt(c_.r^2-(y-c_.y)^2)
        return {x = c_.x - dr, y = c_.x + dr}  -- left and right x-coordinates
    end

    -- Collect all top (y + r) and bottom (y - r) edges of circles to find vertical bounds
    local ys = moses.map(c, function(v)
        return v.y + v.r  -- top edge of each circle
    end)
    ys = moses.append(ys, moses.map(c, function(v)
        return v.y - v.r  -- bottom edge of each circle
    end))

    -- Determine the discrete scanline range:
    -- Convert min/max y-values into integer indices scaled by `precision`
    -- (Use `table.unpack` for Lua 5.2+; use `unpack` for LuaJIT --
    -- see commented alternatives)
    local mins = math.floor(math.min(table.unpack(ys))/precision)  -- comment this line first to run on LuaJIT
    -- local mins = math.floor(math.min(unpack(ys)) / precision)  -- uncomment this line to run on LuaJIT
    local maxs = math.ceil(math.max(table.unpack(ys))/precision)   -- comment this line first to run on LuaJIT
    -- local maxs = math.ceil(math.max(unpack(ys)) / precision)   -- uncomment this line to run on LuaJIT

    local total = 0  -- Accumulates total horizontal length across all scanlines

    -- Generate actual y-coordinates for each scanline
    local coords = moses.map(moses.range(mins, maxs+1), function(x)
        return precision * x
    end)

    -- Sweep horizontally across each scanline
    for _, y in ipairs(coords) do
        local right = -math.huge  -- Tracks the rightmost `x` covered so far in this scanline

        -- Step 1: Select only circles that intersect the current horizontal line at y
        local intervals = moses.select(c, function(c_)
            return math.abs(y-c_.y) < c_.r  -- true if `|dy| < radius` → intersection exists
        end)

        -- Step 2: Convert each intersecting circle into its x-interval (chord)
        intervals = moses.map(intervals, function(c_)
            return section(c_, y)
        end)

        -- Step 3: Sort intervals by their left endpoint (x)
        table.sort(intervals, function(c1, c2)
            return c1.x < c2.x
        end)

        -- Step 4: Merge overlapping intervals and accumulate total covered width
        for _, interval in ipairs(intervals) do
            -- Only add the portion of the interval not already covered
            if interval.y > right then
                -- Add uncovered segment: from `max(left, previous_right`) to `current_right`
                total = total + interval.y - math.max(interval.x, right)
                right = interval.y  -- update the rightmost covered x
            end
        end
    end

    -- Multiply total horizontal length by vertical step size to get approximate area
    return total * precision
end
