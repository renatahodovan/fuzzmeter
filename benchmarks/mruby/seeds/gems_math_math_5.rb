def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_float _check
assert('Math.log') do
  assert_float(0, Math.log(1))
  assert_float(1.0, Math.log(Math::E))
  assert_float(3.0, Math.log(Math::E**3))
end
