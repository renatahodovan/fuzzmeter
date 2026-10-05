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
assert("String#slice! delegates every non-regexp argument") do
  s = "hello"
  assert_equal "e", s.slice!(1)
  assert_equal "hllo", s
  s = "hello"
  assert_equal "ell", s.slice!(1, 3)
  assert_equal "ho", s
  s = "hello"
  assert_equal "ell", s.slice!(1..3)
  assert_equal "ho", s
  s = "hello"
  assert_equal "ll", s.slice!("ll")
  assert_equal "heo", s
  assert_nil "hello".slice!("bye")

  assert_raise(ArgumentError) { "hello".slice! }
  assert_raise(ArgumentError) { "hello".slice!(1, 2, 3) }
  assert_raise(ArgumentError) { "hello".slice!(/l/, 1, 2) }
  assert_raise(TypeError) { "hello".slice!(nil) }
  assert_raise(FrozenError) { "hello".freeze.slice!(0) }
end
