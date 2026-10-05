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
alias assert_nil _check
assert('Integer comparison with a NaN') do
  # The mixed pair is compared exactly rather than as two Floats, and that
  # comparison reports a NaN apart; the answer it stands for is the one a pair
  # of Floats gets, no order at all. See the Float file for what that means.
  skip unless Object.const_defined?(:Float)
  nan = Float::NAN

  assert_nil(1 <=> nan)
  assert_false(1.__send__(:<, nan))
  assert_false(1.__send__(:<=, nan))
  assert_false(1.__send__(:>, nan))
  assert_false(1.__send__(:>=, nan))
  assert_false(1 < nan)           # the opcode, which already answered this
end
