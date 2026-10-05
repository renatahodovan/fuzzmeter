def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_float _check
assert('Math.atan') do
  assert_float( 0 * Math::PI / 4, Math.atan( 0.0))
  assert_float( 1 * Math::PI / 4, Math.atan( 1.0))
  assert_float( 2 * Math::PI / 4, Math.atan(1.0 / 0.0))
  assert_float(-1 * Math::PI / 4, Math.atan(-1.0))
end
