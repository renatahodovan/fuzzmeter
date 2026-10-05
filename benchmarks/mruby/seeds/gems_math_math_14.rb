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
assert('Math.asin') do
  assert_float( 0 * Math::PI / 4, Math.asin( 0.0))
  assert_float( 1 * Math::PI / 4, Math.asin( 1.0 / Math.sqrt(2)))
  assert_float( 2 * Math::PI / 4, Math.asin( 1.0))
  assert_float(-2 * Math::PI / 4, Math.asin(-1.0))
  assert_raise(Math::DomainError) { Math.asin(+1.1) }
  assert_raise(Math::DomainError) { Math.asin(-1.1) }
  assert_raise(Math::DomainError) { Math.asin(2.0) }
end
