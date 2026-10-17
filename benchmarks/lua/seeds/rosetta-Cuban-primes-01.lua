local function isprime(n)
  if (n <= 1) then return false end
  local limit = sqrt(n)
  for i,p in ipairs(primes) do
    if (n % p == 0) then return false end
    if (p > limit) then return true end
  end
  error("insufficient list of primes")
end
local write, format = io.write, string.format
