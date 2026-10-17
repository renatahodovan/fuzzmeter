function ulam(n)
  local ulams, nways, i = { 1,2 }, { 0,0,1 }, 3
  repeat
    if nways[i] == 1 then
      for j = 1, #ulams do
        local sum = i + ulams[j]
        nways[sum] = (nways[sum] or 0) + 1
      end
      ulams[#ulams+1] = i
    end
    i = i + 1
  until #ulams == n
  return ulams[#ulams]
end
