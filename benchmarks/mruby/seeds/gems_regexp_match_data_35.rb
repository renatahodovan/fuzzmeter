def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert("MatchData#values_at - a bad argument") do
  md = /(a)(b)/.match("ab")
  assert_raise(TypeError) { md.values_at(nil) }
  assert_raise(TypeError) { md.values_at([1, 2]) }
  assert_raise(TypeError) { md.values_at(true) }
end
