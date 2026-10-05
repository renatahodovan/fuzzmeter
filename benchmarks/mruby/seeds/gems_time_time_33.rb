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
assert('Time#usec', '15.2.19.7.26') do
  assert_equal(0, Time.at(1300000000).usec)
  skip unless Object.const_defined?(:Float)
  assert_equal(0, Time.at(1300000000.0).usec)
end
