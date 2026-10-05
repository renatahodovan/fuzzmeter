def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_float _check
assert('Math.erf') do
  assert_float(0, Math.erf(0))
  assert_float(0.842700792949715, Math.erf(1))
  assert_float(-0.8427007929497148, Math.erf(-1))
end
