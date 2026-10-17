SECONDS_IN_A_DAY = 60 * 60 * 24
function parseDate (str)
  local y, m, d = string.match(str, "(%d+)-(%d+)-(%d+)")
  return os.time({year = y, month = m, day = d})
end
