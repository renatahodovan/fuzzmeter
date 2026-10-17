function rule(t)
  for i=1,#t do for j=i+1,#t do if t[i]==t[j] then return false end end end
  local s,e,n,d,m,o,r,y = unpack(t)
  return s*1000 + e*100 + 10*n + d + m*1000 + o*100 + r*10 + e == m*10000 + o*1000 + n*100 + e*10 + y
end
