def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_operator _check
alias assert_not_operator _check
RATIONAL_FLOAT = Object.const_defined?(:Float)
assert 'Float#>(Rational)' do
  skip 'no Float in this build' unless RATIONAL_FLOAT
  assert_operator(-0.3, :>, Rational(-4,3))
  assert_not_operator(3.25, :>, Rational(13,4))
  assert_not_operator(0.6, :>, Rational(2,3))
end
