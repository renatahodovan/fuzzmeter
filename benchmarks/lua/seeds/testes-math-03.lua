local function checkcompt (msg, code)
  checkerror(msg, assert(load(code)))
end
