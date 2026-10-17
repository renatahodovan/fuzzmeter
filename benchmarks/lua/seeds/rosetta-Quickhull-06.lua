local function quickHull3d(point, totp)
  local hull = getStart(point, totp)
  -- init queue
  queue = { hull.index }
  for _,nbr in ipairs(FAC[hull.index].n) do
    table.insert(queue, nbr)
  end
  local snew = hull.index

  while #queue>0 do
    local nf = table.remove(queue,1)
    local face = FAC[nf]
    if face.isdel or #pts[nf]==0 then
      if not face.isdel then snew = nf end
    else
      -- farthest point from face
      local p = pts[nf][1]
      for i=2,#pts[nf] do
        local v = pts[nf][i]
        if gtr(distPointPlane(v,face.p), distPointPlane(p,face.p)) then
          p = v
        end
      end
      -- find horizon
      TIME = TIME + 1
      resfdel = {}
      local s = hull:getHorizon(nf, p, resfdel)

      -- build new faces around horizon
      resfnew = {}
      TIME = TIME + 1
      local from = -1
      local lastf, fstf = -1, -1
      while vistime[s] ~= TIME do
        vistime[s] = TIME
        local net, adj = 0,0
        if e[1][s].netid == from then
          net = e[2][s].netid; adj = e[2][s].facetid
        else
          net = e[1][s].netid; adj = e[1][s].facetid
        end
        -- find indices of s and net on face adj
        local pt1,pt2 = 1,1
        for i=1,3 do
          if point[s]:eq(FAC[adj].p:vecAt(i)) then pt1=i end
          if point[net]:eq(FAC[adj].p:vecAt(i)) then pt2=i end
        end
        if (pt1%3)+1 ~= pt2 then pt1,pt2 = pt2,pt1 end
        -- create new facet
        local nfnew = Facet.new()
        nfnew.p = Plane.new(FAC[adj].p:vecAt(pt2),
                            FAC[adj].p:vecAt(pt1), p)
        table.insert(FAC,nfnew)
        nfnew.id = #FAC
        table.insert(pts,{})
        table.insert(resfnew, nfnew.id)

        -- link adjacency
        nfnew.n[1] = adj
        FAC[adj].n[pt1] = nfnew.id
        if lastf~=-1 then
          local A1,A2 = nfnew.p:vecAt(2), FAC[lastf].p.u
          if A1:eq(A2) then
            nfnew.n[2], FAC[lastf].n[3] = lastf, nfnew.id
          else
            nfnew.n[3], FAC[lastf].n[2] = lastf, nfnew.id
          end
        else
          fstf = nfnew.id
        end
        lastf = nfnew.id
        from, s = s, net
      end

      -- close loop
      local A1,A2 = FAC[fstf].p:vecAt(2), FAC[lastf].p.u
      if A1:eq(A2) then
        FAC[fstf].n[2], FAC[lastf].n[3] = lastf, fstf
      else
        FAC[fstf].n[3], FAC[lastf].n[2] = lastf, fstf
      end

      -- collect deleted points
      respt = {}
      for _,fid in ipairs(resfdel) do
        for _,v in ipairs(pts[fid]) do
          table.insert(respt, v)
        end
        pts[fid] = {}
      end

      -- reassign
      for _,v in ipairs(respt) do
        if v~=p then
          for _,fid in ipairs(resfnew) do
            if isAbove(v,FAC[fid].p) then
              table.insert(pts[fid], v)
              break
            end
          end
        end
      end

      -- enqueue new faces
      for _,fid in ipairs(resfnew) do
        table.insert(queue, fid)
      end
    end
  end

  hull.index = snew
  return hull
end
