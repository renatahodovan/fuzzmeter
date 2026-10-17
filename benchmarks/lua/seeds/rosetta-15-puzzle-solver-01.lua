local function state(patt, move)
  local node = {}
  for k,v in pairs(patt) do node[k] = v end
  if (move) then
    local e = node.e
    local ep = e + move
    node[e], node[ep] = node[ep], 0
    node.e, node.m = ep, move
  end
  return node
end
local function successors(node)
  local moves = succmoves[node.e]
  local i, n = 0, #moves
  return function()
    i = i + 1
    if (i <= n) then
      return state(node, moves[i]), 1
    end
  end
end
local function h(node)
  local sum, ijx, jix, t = 0, 1, 1
  for i = 1, 4 do
    local colmax, rowmax = 0, 0
    for j = 1, 4 do
      t = node[ijx]
      sum = sum + manhdists[ijx][t] -- manhattan
      if (i2r[t] == i) then -- row conflicts
        if (t > rowmax) then rowmax=t else sum=sum+2 end
      end
      t = node[jix]
      if (i2c[t] == i) then -- col conflicts
        if (t > colmax) then colmax=t else sum=sum+2 end
      end
      ijx, jix = ijx+1, jix+4
    end
    jix = jix - 15
  end
  return sum
end
local function printnode(node)
  print("+--+--+--+--+")
  for i = 0, 12, 4 do
    print( string.format("|%2d|%2d|%2d|%2d|", node[i+1], node[i+2], node[i+3], node[i+4]) )
    print("+--+--+--+--+")
  end
end
