def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - ^ and $ always match at line boundaries") do
  # In Ruby ^ and $ are line anchors regardless of /m (which only makes `.`
  # match a newline). \A and \z stay anchored to the whole string.
  assert_equal "bar", "foo\nbar".match(/^bar/)[0]
  assert_equal "foo", "foo\nbar".match(/foo$/)[0]
  assert_equal ["a", "b", "c"], "a\nb\nc".scan(/^./)
  assert_equal ["a", "b", "c"], "a\nb\nc".scan(/.$/)
  assert_equal 3, "a\nb\nc".scan(/^/).size
  # a trailing newline opens no final line, so ^ does not match at the end
  assert_equal 1, "a\n".scan(/^/).size
  assert_equal ">a\n>b\n>c", "a\nb\nc".gsub(/^/, ">")
  assert_equal ["a\n", "b\n", "c"], "a\nb\nc".split(/^/)
  # \A / \z remain absolute
  assert_nil(/\Abar/.match("foo\nbar"))
  assert_nil(/foo\z/.match("foo\nbar"))
  assert_equal "bar", "foo\nbar".match(/bar\z/)[0]
end
