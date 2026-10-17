do  -- errors in error handle that not necessarily go forever
  local function err (n)   -- function to be used as message handler
    -- generate an error unless n is zero, so that there is a limited
    -- loop of errors
    if type(n) ~= "number" then   -- some other error?
      return n   -- report it
    elseif n == 0 then
      return "END"   -- that will be the final message
    else error(n - 1)   -- does the loop
    end
  end

  local res, msg = xpcall(error, err, 170)
  assert(not res and msg == "END")

  -- too many levels
  local res, msg = xpcall(error, err, 300)
  assert(not res and msg == "C stack overflow")
end
