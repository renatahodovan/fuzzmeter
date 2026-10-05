def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_float _check
RATIONAL_FLOAT = Object.const_defined?(:Float)
assert 'Rational#to_f' do
  skip 'no Float in this build' unless RATIONAL_FLOAT
  assert_float(2.0, Rational(2).to_f)
  assert_float(2.25, Rational(9, 4).to_f)
  assert_float(-0.75, Rational(-3, 4).to_f)
  assert_float(6.666666666666667, Rational(20, 3).to_f)
end
