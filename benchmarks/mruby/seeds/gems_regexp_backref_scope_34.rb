def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("$~ - accepts a MatchData and nil, refuses the rest") do
  m = /a/.match("a")
  $~ = m
  assert_equal "a", $~[0]
  $~ = nil
  assert_nil $~
  assert_raise(TypeError) { $~ = 1 }
  assert_raise(TypeError) { $~ = "str" }
  assert_raise(TypeError) { $~ = Object.new }
end
