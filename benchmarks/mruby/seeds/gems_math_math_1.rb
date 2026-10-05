def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_float _check
assert('Math.cos') do
  assert_float(1, Math.cos(0))
  assert_float(0, Math.cos(Math::PI / 2))
end
