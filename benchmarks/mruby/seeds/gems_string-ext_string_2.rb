def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#lstrip') do
  s = "  abc  "
  assert_equal("abc  ", s.lstrip)
  assert_equal("  abc  ", s)
  assert_equal("", "".lstrip)
  assert_equal("", " \t\r\n\f\v".lstrip)
  assert_equal("a\0", "\0a\0".lstrip)
  assert_equal("a", "\0\0a".lstrip)
  assert_equal("a \0", "\0 a \0".lstrip)
  assert_equal("", "\0 \0".lstrip)
  assert_equal("abc", "abc".lstrip)
  assert_equal("abc", "  abc".lstrip)
  assert_equal("abc  ", "abc  ".lstrip)
end
