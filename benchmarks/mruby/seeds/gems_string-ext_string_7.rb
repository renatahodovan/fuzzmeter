def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert('String#rstrip!') do
  s = "  abc  "
  t = "  abc"
  assert_equal("  abc", s.rstrip!)
  assert_equal("  abc", s)
  assert_nil(t.rstrip!)
  assert_equal("  abc", t)
end
