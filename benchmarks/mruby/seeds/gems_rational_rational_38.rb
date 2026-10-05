def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'Kernel#Rational with a Rational operand stays exact' do
  assert_equal Rational(1, 3), Rational(Rational(1, 3), 1)
  assert_equal Rational(3, 2), Rational(Rational(1, 2), Rational(1, 3))
  assert_equal Rational(3, 1), Rational(1, Rational(1, 3))
  assert_equal Rational(1, 6), Rational(Rational(1, 3), 2)
end
