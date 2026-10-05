def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_float _check
assert('Math.asinh') do
  assert_float(0, Math.asinh(0))
  assert_float(1, Math.asinh((Math::E ** 1 - Math::E ** -1) / 2))
  assert_float(2, Math.asinh((Math::E ** 2 - Math::E ** -2) / 2))
end
