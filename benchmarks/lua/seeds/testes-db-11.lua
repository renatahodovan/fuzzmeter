function g (...)
  local arg = {...}
  do local a,b,c; a=math.sin(40); end
  local feijao
  local AAAA,B = "xuxu", "abacate"
  f(AAAA,B)
  assert(AAAA == "pera" and B == "manga")
  do
     global *
     local B = 13
     global<const> assert
     local x,y = debug.getlocal(1,6)
     assert(x == 'B' and y == 13)
  end
end
