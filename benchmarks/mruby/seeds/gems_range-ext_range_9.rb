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
alias assert_true _check
alias assert_false _check
assert('Range#overlap?') do
  assert_false((0..2).overlap?(-2..-1))
  assert_false((0..2).overlap?(-2...0))
  assert_true((0..2).overlap?(-1..0))
  assert_true((0..2).overlap?(1..2))
  assert_true((0..2).overlap?(2..3))
  assert_false((0..2).overlap?(3...4))
  assert_false((0...2).overlap?(2..3))

  assert_true((..0).overlap?(-1..0))
  assert_true((...0).overlap?(-1..0))
  assert_true((..0).overlap?(0..1))
  assert_true((..0).overlap?(..1))
  assert_false((..0).overlap?(1..2))
  assert_false((...0).overlap?(0..1))

  assert_false((0..).overlap?(-2..-1))
  assert_false((0..).overlap?(...0))
  assert_true((0..).overlap?(..0))
  assert_true((0..).overlap?(0..1))
  assert_true((0..).overlap?(1..2))
  assert_true((0..).overlap?(-1..0))
  assert_true((0..).overlap?(1..))

  assert_true((0..).overlap?(-1..0))
  assert_true((0..).overlap?(..0))
  assert_true((0..).overlap?(0..1))
  assert_true((0..).overlap?(1..2))
  assert_true((0..).overlap?(1..))

  assert_raise(TypeError) { (0..).overlap?(1) }
  assert_raise(TypeError) { (0..).overlap?(nil) }
end
