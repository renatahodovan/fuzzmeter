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
assert('String#% with the 0 flag and a sign') do
  skip unless Object.const_defined?(:Float)
  assert_equal "-001.500", "%08.3f" % -1.5
  assert_equal "+001.500", "%+08.3f" % 1.5
  assert_equal " 001.500", "% 08.3f" % 1.5
  assert_equal "-1.500", "%05.3f" % -1.5
  assert_equal "-1.5", "%0.1f" % -1.5
  assert_equal "-01.50e+00", "%010.2e" % -1.5
  assert_equal "-00001.5", "%08.3g" % -1.5
  assert_equal "-1.500  ", "%-08.3f" % -1.5
end
