def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
RATIONAL_FLOAT = Object.const_defined?(:Float)
assert 'Rational#eql?' do
  assert_true  Rational(2,1).eql?(Rational(2,1))
  assert_true  Rational(1,2).eql?(Rational(2,4))
  assert_false Rational(2,1).eql?(2)
  if RATIONAL_FLOAT
    assert_false Rational(1,2).eql?(0.5)
  end
  assert_false 2.eql?(Rational(2,1))
  assert_false Rational(2,1).eql?(nil)
end
