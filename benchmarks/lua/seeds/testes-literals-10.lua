local c = string.format("return %q", s)
assert(assert(load(c))() == s)
assert(not load"a = 'non-ending string")
assert(not load"a = 'non-ending string\n'")
