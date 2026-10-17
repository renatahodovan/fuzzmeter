function get(key)
  return (function(arg) return arg[key] end)
end
function is_pythagorean(arg)
  return (arg.x^2 + arg.y^2 == arg.z^2)
end
