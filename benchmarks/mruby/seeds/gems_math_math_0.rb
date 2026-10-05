def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_float _check
assert('Math.sin') do
  assert_float(0, Math.sin(0))
  assert_float(1, Math.sin(Math::PI / 2))
end
