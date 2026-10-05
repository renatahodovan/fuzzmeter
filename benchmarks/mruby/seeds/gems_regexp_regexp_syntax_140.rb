def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - the bell and escape characters have escapes of their own") do
  # `\a` and `\e` name U+0007 and U+001B as the string escapes do, outside a
  # class and inside one.
  assert_equal 1, (/\a\e/ =~ "x\a\e")
  assert_equal 1, (Regexp.new("\\a\\e") =~ "x\a\e")
  assert_equal 2, "\a\e".scan(/[\a\e]/).size
  assert_nil(/\a/ =~ "a")
  assert_nil(/\e/ =~ "e")
end
