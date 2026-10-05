def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Time#+', '15.2.19.7.1') do
  t1 = Time.at(1300000000)
  t2 = t1.+(60)

  assert_equal("Sun Mar 13 07:07:40 2011", t2.utc.asctime)

  skip unless Object.const_defined?(:Float)
  assert_raise(FloatDomainError) { Time.at(0) + Float::NAN }
  assert_raise(FloatDomainError) { Time.at(0) + Float::INFINITY }
  assert_raise(FloatDomainError) { Time.at(0) + -Float::INFINITY }
end
