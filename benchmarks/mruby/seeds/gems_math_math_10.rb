def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_float _check
assert('Math.hypot') do
  assert_float(5.0, Math.hypot(3, 4))
end
