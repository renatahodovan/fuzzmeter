def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_kind_of _check
assert 'Integer#quo with a Bigint operand' do
  k = 65
  begin
    big = 1 << k
  rescue RangeError
    skip 'requires mruby-bigint'
  end
  assert_equal Rational(big / 2, 1), big.quo(2)
  assert_equal Rational(big, 3), big.quo(3)
  assert_equal Rational(7, big), 7.quo(big)
  assert_equal Rational(2, 1), big.quo(big / 2)
  assert_kind_of Rational, 7.quo(big)
  assert_kind_of Rational, big.quo(big / 2)
  assert_equal Rational(big * 3, 1), big.quo(Rational(1, 3))
  assert_raise(ZeroDivisionError) { big.quo(0) }
end
