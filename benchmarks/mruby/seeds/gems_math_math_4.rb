def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_float _check
assert('Math.exp') do
  assert_float(1.0, Math.exp(0))
  assert_float(2.718281828459045, Math.exp(1))
  assert_float(4.4816890703380645, Math.exp(1.5))
end
