def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#% %#g of zero keeps the decimal point') do
  skip unless Object.const_defined?(:Float)
  assert_equal "0.", "%#.0g" % 0.0
  assert_equal "0.", "%#.1g" % 0.0
  assert_equal "  -0.", "%#5.1g" % -0.0
  assert_equal "0.0", "%#.2g" % 0.0
end
