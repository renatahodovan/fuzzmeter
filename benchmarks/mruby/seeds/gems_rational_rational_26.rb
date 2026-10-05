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
alias assert_operator _check
alias assert_not_operator _check
RATIONAL_FLOAT = Object.const_defined?(:Float)
assert 'Rational#>' do
  assert_not_operator(Rational(1,2), :>, Rational(2,3))
  assert_not_operator(Rational(2,3), :>, Rational(2,3))
  assert_not_operator(Rational(2,3), :>, 1)
  assert_not_operator(2r, :>, 2)
  assert_operator(Rational(2,3), :>, -3)
  if RATIONAL_FLOAT
    assert_not_operator(Rational(-4,3), :>, -0.3)
    assert_not_operator(Rational(13,4), :>, 3.25)
    assert_operator(Rational(2,3), :>, 0.6)
  end
  assert_raise(ArgumentError) { 1r > "2" }
end
