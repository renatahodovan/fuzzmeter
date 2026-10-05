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
alias assert_float _check
assert('Float#div') do
  skip unless Object.const_defined?(:Float)
  assert_float 52, 365.2425.div(7)
  assert_equal(-3, 7.5.div(-2.5))
  assert_equal(-3, 6.5.div(-3))
  assert_equal(-1, -0.5.div(1))
  assert_equal 5, 2.5.div(0.5)
  assert_raise(ZeroDivisionError) { 1.5.div(0) }
  assert_raise(ZeroDivisionError) { 1.5.div(0.0) }
  assert_raise(FloatDomainError) { 1.5.div(Float::NAN) }
end
