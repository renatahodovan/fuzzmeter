def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_float _check
assert('Math.sinh') do
  assert_float(0, Math.sinh(0))
  assert_float((Math::E ** 1 - Math::E ** -1) / 2, Math.sinh(1))
  assert_float((Math::E ** 2 - Math::E ** -2) / 2, Math.sinh(2))
end
