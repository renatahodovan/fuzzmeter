function isValid( pos )
    return pos.x > 0 and pos.x <= mapW
           and pos.y > 0 and pos.y <= mapH
           and map[pos.x + mapW * pos.y - mapW] == 0
end
function calcDist( p1 )
    local x, y = goal.x - p1.x, goal.y - p1.y
    return math.abs( x ) + math.abs( y )
end
