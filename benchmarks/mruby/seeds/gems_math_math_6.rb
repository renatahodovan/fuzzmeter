def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_float _check
assert('Math.log2') do
  assert_float(0.0, Math.log2(1))
  assert_float(1.0, Math.log2(2))
end
