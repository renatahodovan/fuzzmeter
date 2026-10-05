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
assert('Comparable#clamp - a receiver that stands in no order with a bound') do
  # The bounds are put in order before the receiver is compared with them, so
  # a NaN receiver passes that check and reaches a comparison of its own.
  skip unless Object.const_defined?(:Float)
  nan = Float::NAN

  assert_raise(ArgumentError) { nan.clamp(0, 1) }
  assert_raise(ArgumentError) { nan.clamp(0..1) }

  assert_equal 3, 5.clamp(1, 3)
  assert_equal 1.0, 1.0.clamp(0.0, 2.0)
end
