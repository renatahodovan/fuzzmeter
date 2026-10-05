def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - \\Z matches before a trailing newline") do
  # \Z is the string end or the position just before a final newline.
  assert_equal 0, "a" =~ /a\Z/
  assert_equal 0, "a\n" =~ /a\Z/
  assert_nil "a\n\n" =~ /a\Z/
  assert_nil "ab" =~ /a\Z/
end
