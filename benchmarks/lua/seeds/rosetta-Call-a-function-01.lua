print(("this is backwards uppercase"):gsub("%w+", function (s) return s:upper():reverse() end))
local iter, obj, start = ipairs { 1, 2, 3 }
print(select("#", (function () end)())) --> 0
