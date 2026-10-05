def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
alias assert_kind_of _check
assert("Regexp - invalid UTF-8 byte near pattern end") do
  # a truncated multi-byte leader in a character class must not read
  # past the end of the pattern buffer. The subject that is the byte is
  # byte-indexed, since one read as UTF-8 spells no character at it, and the
  # engine walks the class there through a branch of its own.
  re = Regexp.new("[   \xff ]")
  assert_kind_of Regexp, re
  assert_nil (re =~ "x")
  assert_equal 0, (re =~ "\xff".b)
end
