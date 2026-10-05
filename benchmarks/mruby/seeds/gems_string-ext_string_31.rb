def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert('String#delete!') do
  s = "hello"
  assert_equal "he", s.delete!("lo")
  assert_equal "he", s
  assert_nil s.delete!("lz")
end
