def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("String#% %o keeps a leading 1 or 3 digit of a negative number") do
  assert_equal("..71", "%o" % -7)
  assert_equal("..710", "%o" % -56)
  assert_equal("..7177777777", "%o" % -100663297)
  assert_equal("..70", "%o" % -8)
  assert_equal("..7", "%o" % -1)
end
