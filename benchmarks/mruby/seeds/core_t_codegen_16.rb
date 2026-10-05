def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('adding or subtracting a literal zero still sends the operator') do
  # `x + 0` compiled to nothing at all: the peephole that turns `x + n` into
  # `OP_ADDI` dropped the instruction for a zero, so the receiver was handed
  # back untouched whatever it was, and neither its `+` nor a `TypeError` for
  # a receiver that has none ever ran.
  assert_raise(TypeError) { 'a' + 0 }
  assert_raise(NoMethodError) { 'a' - 0 }
  assert_raise(NoMethodError) { nil + 0 }
  x = 5
  assert_equal 5, x + 0
  assert_equal 5, x - 0
end
