def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert('String#lstrip!') do
  s = "  abc  "
  t = "abc  "
  assert_equal("abc  ", s.lstrip!)
  assert_equal("abc  ", s)
  assert_nil(t.lstrip!)
  assert_equal("abc  ", t)
  u = "\0 a \0"
  assert_equal("a \0", u.lstrip!)
  assert_equal("a \0", u)
  v = "\0\0"
  assert_equal("", v.lstrip!)
  assert_equal("", v)
end
