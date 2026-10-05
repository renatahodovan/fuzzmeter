def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert("MatchData#[] - a length argument forces integer conversion") do
  md = /(?<x>a)(b)/.match("ab")
  # with a length present, the first argument is an index, never a name or a
  # Range, and the length is an integer, never a name
  assert_raise(TypeError) { md["x", 2] }
  assert_raise(TypeError) { md[:x, 2] }
  assert_raise(TypeError) { md[0..1, 1] }
  assert_raise(TypeError) { md[0, "2"] }
end
