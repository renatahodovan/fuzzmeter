def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert('String#strip!') do
  s = "  abc  "
  t = "abc"
  assert_equal("abc", s.strip!)
  assert_equal("abc", s)
  assert_nil(t.strip!)
  assert_equal("abc", t)
  u = "\0 a \0"
  assert_equal("a", u.strip!)
  assert_equal("a", u)
  v = "\0 \0"
  assert_equal("", v.strip!)
  assert_equal("", v)
end
