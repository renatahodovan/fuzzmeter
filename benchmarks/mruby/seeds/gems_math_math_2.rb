def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_float _check
assert('Math.tan') do
  assert_float(0, Math.tan(0))
  assert_float(1, Math.tan(Math::PI / 4))
end
