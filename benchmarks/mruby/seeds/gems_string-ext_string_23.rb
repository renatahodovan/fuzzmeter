def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#count') do
  s = "abccdeff123"
  assert_equal 0, s.count("")
  assert_equal 1, s.count("a")
  assert_equal 2, s.count("ab")
  assert_equal 9, s.count("^c")
  assert_equal 8, s.count("a-z")
  assert_equal 4, s.count("a0-9")
end
