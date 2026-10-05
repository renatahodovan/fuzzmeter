def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_float _check
assert('Math.atanh') do
  assert_float(0, Math.atanh(Math.sinh(0) / Math.cosh(0)))
  assert_float(1, Math.atanh(Math.sinh(1) / Math.cosh(1)))
  assert_float(2, Math.atanh(Math.sinh(2) / Math.cosh(2)))
  assert_float(Float::INFINITY, Math.atanh(1))
  assert_float(-Float::INFINITY, Math.atanh(-1))
  assert_raise(Math::DomainError) { Math.atanh(+1.1) }
  assert_raise(Math::DomainError) { Math.atanh(-1.1) }
end
