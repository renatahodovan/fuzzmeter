function LSystem(axiom, rules, reps)
  for i = 1, reps do
    axiom = axiom:gsub("(.)", function(c) return rules[c] or c end)
  end
  return axiom
end
function KochPath(reps) return LSystem("F--F--F--", { F = "F+F--F+F" }, reps) end
