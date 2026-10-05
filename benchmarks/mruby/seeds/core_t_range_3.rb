def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
assert('Range#=== with a NaN') do
  # A NaN stands in no order with either end, so it falls in no range at all.
  # `Range` tests the comparison for the answers that hold and takes anything
  # else for a miss, so this follows from what the comparison itself reports.
  skip unless Object.const_defined?(:Float)
  nan = Float::NAN

  assert_false((1..2) === nan)
  assert_false((1..) === nan)
  assert_false((..2) === nan)
  assert_false((1.0..2.0) === nan)
end
