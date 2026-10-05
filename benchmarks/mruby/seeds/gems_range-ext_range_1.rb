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
assert('Range#cover? with a NaN') do
  # `cover?` reads the same comparison `===` does, and an endless range answers
  # a covered range by testing that comparison for the pair it cannot compare,
  # which a NaN now is.
  skip unless Object.const_defined?(:Float)
  nan = Float::NAN

  assert_false (1..2).cover?(nan)
  assert_false (1..).cover?(nan)
  assert_false (..2).cover?(nan)
  assert_false (1..).cover?(nan..)
end
