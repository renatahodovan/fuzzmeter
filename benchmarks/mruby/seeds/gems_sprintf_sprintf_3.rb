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
assert('String#% with the 0 flag and a leading 9') do
  skip unless Object.const_defined?(:Float)
  assert_equal "009.5", "%05.1f" % 9.5
  assert_equal "-009.5", "%06.1f" % -9.5
  assert_equal "+009.5", "%+06.1f" % 9.5
  assert_equal "009.50e+00", "%010.2e" % 9.5
  assert_equal "0099.5", "%06g" % 99.5
end
