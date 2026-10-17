  code = string.format([[
    return function (_ENV)
      local dummy = {%s}  -- fill initial positions in constant table,
      -- so that initialization must use registers for global names
      global a, b, c = 10, 20, 30
    end]], code)
