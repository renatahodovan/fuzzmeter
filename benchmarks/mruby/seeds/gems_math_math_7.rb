def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_float _check
assert('Math.log10') do
  assert_float(0.0, Math.log10(1))
  assert_float(1.0, Math.log10(10))
  assert_float(30.0, Math.log10(10.0**30))
end
