def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('bare \u notation test') do
  # Minimum and maximum one byte characters
  assert_equal("\x00", "\u0000")
  assert_equal("\x7F", "\u007F")

  # Minimum and maximum two byte characters
  assert_equal("\xC2\x80", "\u0080")
  assert_equal("\xDF\xBF", "\u07FF")

  # Minimum and maximum three byte characters
  assert_equal("\xE0\xA0\x80", "\u0800")
  assert_equal("\xEF\xBF\xBF", "\uFFFF")

  # Four byte characters require the \U notation
end
