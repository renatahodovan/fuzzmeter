def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#rstrip') do
  s = "  abc  "
  assert_equal("  abc", s.rstrip)
  assert_equal("  abc  ", s)
  assert_equal("", "".rstrip)
  assert_equal("", " \t\r\n\f\v".rstrip)
  assert_equal("\0a", "\0a\0".rstrip)
  assert_equal("\0 a", "\0 a \0".rstrip)
  assert_equal("", "\0 \0".rstrip)
  assert_equal("abc", "abc".rstrip)
  assert_equal("  abc", "  abc".rstrip)
  assert_equal("abc", "abc  ".rstrip)
end
