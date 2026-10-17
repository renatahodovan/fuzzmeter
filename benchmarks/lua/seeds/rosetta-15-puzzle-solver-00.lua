local table_concat = table.concat -- local alias
local function Solver(root, h, successors)
  local pathlist, pathhash, iters
  -- it is required that "h(node)" returns:
  --   0 when "is_goal(node)==true"
  --   >0 when "is_goal(node)==false"
  --   (because it allows for some simplification herein)
  local FOUND = 0 -- ie: "is_goal(node)==true"
  local NOT_FOUND = 1e9 -- some number larger than largest possible f

  local function hash(node)
    return table_concat(node,",")
  end

  local function search(g, bound)
    iters = iters + 1
    --if ((iters % 1000000) == 0) then print("iterations:", iters) end
    local node = pathlist[#pathlist]
    local h = h(node)
    local f = g + h
    if (f > bound) then return f end
    if (h == FOUND) then return FOUND end
    local min = NOT_FOUND
    for succ, cost in successors(node) do
      local succhash = hash(succ)
      if (not pathhash[succhash]) then
        pathlist[#pathlist+1], pathhash[succhash] = succ, true
        local t = search(g+cost, bound)
        if (t == FOUND) then return FOUND end
        if (t < min) then min = t end
        pathlist[#pathlist], pathhash[succhash] = nil, nil
      end
    end
    return min
  end

  return {
    solve = function()
      pathlist = { root }
      pathhash = { [hash(root)] = true }
      iters = 0
      local bound = h(root)
      while true do
        bound = search(0, bound)
        if (bound == FOUND) then return bound, iters, pathlist end
        if (bound == NOT_FOUND) then return bound, iters, nil end
      end
    end
  }
end
local i2c = { [0]=0, 1,2,3,4, 1,2,3,4, 1,2,3,4, 1,2,3,4 } -- convert index to column
local i2r = { [0]=0, 1,1,1,1, 2,2,2,2, 3,3,3,3, 4,4,4,4 } -- convert index to row
local R, U, L, D = 1, -4, -1, 4 -- move indexing values
local movenames = { -- move names
  [0]="", [R]="r", [U]="u", [L]="l", [D]="d"
}
local succmoves = { -- successor directions
  {R,D}, {R,L,D}, {R,L,D}, {L,D},
  {R,U,D}, {R,U,L,D}, {R,U,L,D}, {U,L,D},
  {R,U,D}, {R,U,L,D}, {R,U,L,D}, {U,L,D},
  {R,U}, {R,U,L}, {R,U,L}, {U,L}
}
local manhdists = { -- manhattan distances
  { [0]=0, 0, 1, 2, 3, 1, 2, 3, 4, 2, 3, 4, 5, 3, 4, 5, 6 },
  { [0]=0, 1, 0, 1, 2, 2, 1, 2, 3, 3, 2, 3, 4, 4, 3, 4, 5 },
  { [0]=0, 2, 1, 0, 1, 3, 2, 1, 2, 4, 3, 2, 3, 5, 4, 3, 4 },
  { [0]=0, 3, 2, 1, 0, 4, 3, 2, 1, 5, 4, 3, 2, 6, 5, 4, 3 },
  { [0]=0, 1, 2, 3, 4, 0, 1, 2, 3, 1, 2, 3, 4, 2, 3, 4, 5 },
  { [0]=0, 2, 1, 2, 3, 1, 0, 1, 2, 2, 1, 2, 3, 3, 2, 3, 4 },
  { [0]=0, 3, 2, 1, 2, 2, 1, 0, 1, 3, 2, 1, 2, 4, 3, 2, 3 },
  { [0]=0, 4, 3, 2, 1, 3, 2, 1, 0, 4, 3, 2, 1, 5, 4, 3, 2 },
  { [0]=0, 2, 3, 4, 5, 1, 2, 3, 4, 0, 1, 2, 3, 1, 2, 3, 4 },
  { [0]=0, 3, 2, 3, 4, 2, 1, 2, 3, 1, 0, 1, 2, 2, 1, 2, 3 },
  { [0]=0, 4, 3, 2, 3, 3, 2, 1, 2, 2, 1, 0, 1, 3, 2, 1, 2 },
  { [0]=0, 5, 4, 3, 2, 4, 3, 2, 1, 3, 2, 1, 0, 4, 3, 2, 1 },
  { [0]=0, 3, 4, 5, 6, 2, 3, 4, 5, 1, 2, 3, 4, 0, 1, 2, 3 },
  { [0]=0, 4, 3, 4, 5, 3, 2, 3, 4, 2, 1, 2, 3, 1, 0, 1, 2 },
  { [0]=0, 5, 4, 3, 4, 4, 3, 2, 3, 3, 2, 1, 2, 2, 1, 0, 1 },
  { [0]=0, 6, 5, 4, 3, 5, 4, 3, 2, 4, 3, 2, 1, 3, 2, 1, 0 },
}
