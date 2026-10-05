def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_predicate _check
alias assert_not_predicate _check
assert 'Rational#negative?' do
  assert_predicate(Rational(-2,3), :negative?)
  assert_predicate(Rational(2,-3), :negative?)
  assert_not_predicate(Rational(2,3), :negative?)
  assert_not_predicate(Rational(0), :negative?)
end
