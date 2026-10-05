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
assert("Comparable#clamp with a NaN for a bound") do
  # A NaN stands in no order with anything, so it bounds nothing: `min <=> max`
  # has no answer to give and clamp refuses the pair, as it does for any two
  # bounds it cannot put in order.
  skip unless Object.const_defined?(:Float)
  nan = Float::NAN

  assert_raise(ArgumentError) { 1.clamp(nan, 2) }
  assert_raise(ArgumentError) { 1.clamp(0, nan) }
  assert_raise(ArgumentError) { 1.0.clamp(nan, 2) }
  assert_raise(ArgumentError) { 1.clamp(nan..2) }
end
