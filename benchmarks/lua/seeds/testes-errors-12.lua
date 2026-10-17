local function testrep (init, rep, close, repc, finalresult)
  local function gencode (n)
    return init .. string.rep(rep, n) .. close .. string.rep(repc, n)
  end
  local res, msg = load(gencode(100))   -- 100 levels is OK
  assert(res)
  if (finalresult) then
    assert(res() == finalresult)
  end
  local res, msg = load(gencode(500))   -- 500 levels not ok
  assert(not res and (string.find(msg, "too many") or
                      string.find(msg, "overflow")))
end
testrep("local a", ",a", ";", "")    -- local variables
testrep("local a", ",a", "= 1", ",1")    -- local variables initialized
testrep("local a", ",a", "= f()", "")    -- local variables initialized
testrep("local a; a", ",a", "= 1", ",1")    -- multiple assignment
testrep("local a; a=", "{", "0", "}")   -- constructors
testrep("return ", "(", "2", ")", 2)  -- parentheses
