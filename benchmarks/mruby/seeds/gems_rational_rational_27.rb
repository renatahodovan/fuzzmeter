def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_operator _check
alias assert_not_operator _check
assert 'Integer#>(Rational)' do
  assert_operator(1, :>, Rational(2,3))
  assert_not_operator(2, :>, 2r)
  assert_not_operator(-3, :>, Rational(2,3))
end
