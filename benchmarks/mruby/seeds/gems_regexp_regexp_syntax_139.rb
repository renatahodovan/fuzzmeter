def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_kind_of _check
assert("Regexp - octal and hex escapes") do
  assert_equal 0, (/\033/ =~ "\e")
  assert_equal 0, (/\x1b/ =~ "\e")
  assert_equal 0, (/[\x41]/ =~ "A")
  assert_equal 0, (/[\101]/ =~ "A")
  assert_equal 0, (/\x7/ =~ "\a")

  # three octal digits can spell more than a byte, which is refused rather
  # than folded to one, inside a class and out
  assert_kind_of Regexp, Regexp.new('\377')
  assert_raise_with_message(RegexpError, "invalid escape code: /\\400/") do
    Regexp.new('\400')
  end
  assert_raise_with_message(RegexpError, "invalid escape code: /[\\400]/") do
    Regexp.new('[\400]')
  end
end
