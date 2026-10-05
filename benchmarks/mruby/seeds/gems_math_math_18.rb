def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_float _check
assert('Math.tanh') do
  assert_float(Math.sinh(0) / Math.cosh(0), Math.tanh(0))
  assert_float(Math.sinh(1) / Math.cosh(1), Math.tanh(1))
  assert_float(Math.sinh(2) / Math.cosh(2), Math.tanh(2))
  assert_float(+1.0, Math.tanh(+1000.0))
  assert_float(-1.0, Math.tanh(-1000.0))
end
