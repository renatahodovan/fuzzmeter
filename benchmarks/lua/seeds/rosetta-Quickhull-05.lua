local function getStart(point, totp)
  -- pick 6 extremes
  local pt = {}
  for i=1,6 do pt[i]=point[1] end
  for i=1,totp do
    local v = point[i]
    if gtr(v.x,pt[1].x) then pt[1]=v end
    if gtr(pt[2].x,v.x) then pt[2]=v end
    if gtr(v.y,pt[3].y) then pt[3]=v end
    if gtr(pt[4].y,v.y) then pt[4]=v end
    if gtr(v.z,pt[5].z) then pt[5]=v end
    if gtr(pt[6].z,v.z) then pt[6]=v end
  end
  -- furthest pair
  local s = { pt[1], pt[2], point[1], point[1] }
  for i=1,6 do
    for j=i+1,6 do
      if gtr(distPointPoint(pt[i],pt[j]), distPointPoint(s[1],s[2])) then
        s[1],s[2]=pt[i],pt[j]
      end
    end
  end
  -- furthest from line
  local L = Line.new(s[1],s[2])
  s[3]=pt[1]
  for i=1,6 do
    if gtr(distPointLine(pt[i],L), distPointLine(s[3],L)) then
      s[3]=pt[i]
    end
  end
  -- furthest from plane
  s[4]=point[1]
  local base = Plane.new(s[1],s[2],s[3])
  for i=1,totp do
    if gtr(ABS(distPointPlane(point[i],base)), ABS(distPointPlane(s[4],base))) then
      s[4]=point[i]
    end
  end
  if gtr(0, distPointPlane(s[4],base)) then
    s[2],s[3]=s[3],s[2]
  end
  -- make 4 facets
  local fidx = {}
  for i=1,4 do
    local f = Facet.new()
    table.insert(FAC,f)
    f.id = #FAC
    fidx[i] = #FAC
  end
  FAC[fidx[1]].p = Plane.new(s[1],s[3],s[2])
  FAC[fidx[2]].p = Plane.new(s[1],s[2],s[4])
  FAC[fidx[3]].p = Plane.new(s[2],s[3],s[4])
  FAC[fidx[4]].p = Plane.new(s[3],s[1],s[4])
  -- neighbors
  FAC[fidx[1]].n = { fidx[4], fidx[3], fidx[2] }
  FAC[fidx[2]].n = { fidx[1], fidx[3], fidx[4] }
  FAC[fidx[3]].n = { fidx[1], fidx[4], fidx[2] }
  FAC[fidx[4]].n = { fidx[1], fidx[2], fidx[3] }
  -- prepare pts lists
  for i=1,4 do pts[fidx[i]] = {} end
  -- assign points above each face
  for i=1,totp do
    local v = point[i]
    if not (v:eq(s[1]) or v:eq(s[2]) or v:eq(s[3]) or v:eq(s[4])) then
      for j=1,4 do
        if isAbove(v,FAC[fidx[j]].p) then
          table.insert(pts[fidx[j]], v)
          break
        end
      end
    end
  end
  return ConvexHulls3d.new(fidx[1])
end
