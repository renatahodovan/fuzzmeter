function sq(x)
    return x * x
end
function intersects(p1, p2, cp, r, segment)
    local res = {}
    local x0, y0 = cp.x, cp.y
    local x1, y1 = p1.x, p1.y
    local x2, y2 = p2.x, p2.y
    local A = y2 - y1
    local B = x1 - x2
    local C = x2 * y1 - x1 * y2
    local a = sq(A) + sq(B)
    local b, c
    local bnz = true
    if math.abs(B) >= EPS then
        b = 2 * (A * C + A * B * y0 - sq(B) * x0)
        c = sq(C) + 2 * B * C * y0 - sq(B) * (sq(r) - sq(x0) - sq(y0))
    else
        b = 2 * (B * C + A * B * x0 - sq(A) * y0)
        c = sq(C) + 2 * A * C * x0 - sq(A) * (sq(r) - sq(x0) - sq(y0))
        bnz = false
    end
    local d = sq(b) - 4 * a * c -- discriminant
    if d < 0 then
        return res
    end

    -- checks whether a point is within a segment
    function within(x, y)
        local d1 = math.sqrt(sq(x2 - x1) + sq(y2 - y1)) -- distance between end-points
        local d2 = math.sqrt(sq(x - x1) + sq(y - y1))   -- distance from point to one end
        local d3 = math.sqrt(sq(x2 - x) + sq(y2 - y))   -- distance from point to other end
        local delta = d1 - d2 - d3
        return math.abs(delta) < EPS
    end

    function fx(x)
        return -(A * x + C) / B
    end

    function fy(y)
        return -(B * y + C) / A
    end

    function rxy(x, y)
        if not segment or within(x, y) then
            table.insert(res, {x=x, y=y})
        end
    end

    local x, y
    if d == 0 then
        -- line is tangent to circle, so just one intersect at most
        if bnz then
            x = -b / (2 * a)
            y = fx(x)
            rxy(x, y)
        else
            y = -b / (2 * a)
            x = fy(y)
            rxy(x, y)
        end
    else
        -- two intersects at most
        d = math.sqrt(d)
        if bnz then
            x = (-b + d) / (2 * a)
            y = fx(x)
            rxy(x, y)
            x = (-b - d) / (2 * a)
            y = fx(x)
            rxy(x, y)
        else
            y = (-b + d) / (2 * a)
            x = fy(y)
            rxy(x, y)
            y = (-b - d) / (2 * a)
            x = fy(y)
            rxy(x, y)
        end
    end

    return res
end
