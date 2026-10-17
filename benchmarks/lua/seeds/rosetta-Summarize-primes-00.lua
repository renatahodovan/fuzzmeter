require "math"
function isprime(n)
   for i=2, math.sqrt(n) do
       if math.mod(n, i) == 0 then
	       return false
       end
   end
   return true
end
