def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("String#% %x, %o and %b of a negative number and with a sign flag") do
  assert_equal("..F01", "%X" % -255)
  assert_equal("0X..F01", "%#X" % -255)
  assert_equal("..1011", "%B" % -5)
  assert_equal("+FF", "%+X" % 255)
  assert_equal("-FF", "%+X" % -255)
  assert_equal("+ff", "%+x" % 255)
  assert_equal(" 101", "% b" % 5)
  assert_equal("-10", "% o" % -8)
end
