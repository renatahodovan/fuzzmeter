function main()
    print("The intersection points (if any) between:")

    local cp = {x=3, y=-5}
    local r = 3
    print("  A circle, center " .. pts(cp) .. " with radius " .. r .. ", and:")

    local p1 = {x=-10, y=11}
    local p2 = {x=10, y=-9}
    print("    a line containing the points " .. pts(p1) .. " and " .. pts(p2) .. " is/are:")
    print("      " .. lts(intersects(p1, p2, cp, r, false)))

    p2 = {x=-10, y=12}
    print("    a segment starting at " .. pts(p1) .. " and ending at " .. pts(p2) .. " is/are:")
    print("      " .. lts(intersects(p1, p2, cp, r, true)))

    p1 = {x=3, y=-2}
    p2 = {x=7, y=-2}
    print("    a horizontal line containing the points " .. pts(p1) .. " and " .. pts(p2) .. " is/are:")
    print("      " .. lts(intersects(p1, p2, cp, r, false)))

    cp = {x=0, y=0}
    r = 4
    print("  A circle, center " .. pts(cp) .. " with radius " .. r .. ", and:")

    p1 = {x=0, y=-3}
    p2 = {x=0, y=6}
    print("    a vertical line containing the points " .. pts(p1) .. " and " .. pts(p2) .. " is/are:")
    print("      " .. lts(intersects(p1, p2, cp, r, false)))
    print("    a vertical segment starting at " .. pts(p1) .. " and ending at " .. pts(p2) .. " is/are:")
    print("      " .. lts(intersects(p1, p2, cp, r, true)))

    cp = {x=4, y=2}
    r = 5
    print("  A circle, center " .. pts(cp) .. " with radius " .. r .. ", and:")

    p1 = {x=6, y=3}
    p2 = {x=10, y=7}
    print("    a line containing the points " .. pts(p1) .. " and " .. pts(p2) .. " is/are:")
    print("      " .. lts(intersects(p1, p2, cp, r, false)))

    p1 = {x=7, y=4}
    p2 = {x=11, y=8}
    print("    a segment starting at " .. pts(p1) .. " and ending at " .. pts(p2) .. " is/are:")
    print("      " .. lts(intersects(p1, p2, cp, r, true)))
end
