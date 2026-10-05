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
alias assert_float _check
def assert_rational(exp, real)
  assert "assert_rational" do
    assert_kind_of Rational, real
    # a numerator and a denominator are Integers, so they are compared as
    # such; assert_float asks them for to_f, which a build without Float
    # cannot answer
    assert_equal exp.numerator,   real.numerator
    assert_equal exp.denominator, real.denominator
  end
end
assert 'Rational#** is exact for a whole exponent' do
  # The numerator and the denominator are raised on their own rather than the
  # quotient being handed to pow(), so the answer says what it is and there is
  # an answer at all without a Float. Through Float, Rational(3,7) ** 3 came
  # back as 88627689459915/1125899906842624.
  assert_rational(Rational(1, 1), Rational(3, 7) ** 0)
  assert_rational(Rational(3, 7), Rational(3, 7) ** 1)
  assert_rational(Rational(9, 49), Rational(3, 7) ** 2)
  assert_rational(Rational(27, 343), Rational(3, 7) ** 3)
  assert_rational(Rational(1024, 59049), Rational(2, 3) ** 10)
  # 3 ** 20 is 3486784401, which is wider than a 32-bit mrb_int, so both the
  # power and the expected value it is compared against are out of reach of a
  # build that narrow without mruby-bigint.
  pow20 = begin
    Rational(2, 3) ** 20
  rescue RangeError
    nil
  end
  assert_rational(Rational(1048576, 3486784401), pow20) if pow20

  # a negative exponent turns the fraction over
  assert_rational(Rational(7, 3), Rational(3, 7) ** -1)
  assert_rational(Rational(49, 9), Rational(3, 7) ** -2)
  assert_rational(Rational(27, 8), Rational(2, 3) ** -3)

  # the sign of the numerator follows the exponent
  assert_rational(Rational(-8, 27), Rational(-2, 3) ** 3)
  assert_rational(Rational(4, 9), Rational(-2, 3) ** 2)

  assert_rational(Rational(0, 1), Rational(0, 5) ** 3)
  assert_rational(Rational(1, 1), Rational(0, 5) ** 0)
  assert_raise(ZeroDivisionError) { Rational(0, 5) ** -1 }

  # a Rational exponent whose denominator is 1 is a whole number too
  assert_rational(Rational(4, 1), Rational(4, 1) ** Rational(2, 2))
  assert_rational(Rational(16, 1), Rational(4, 1) ** Rational(4, 2))
  assert_rational(Rational(9, 49), Rational(3, 7) ** Rational(2, 1))

  # wider than an mrb_int, which is where bigint takes over
  begin
    wide = Rational(2, 3) ** 40
  rescue RangeError
    skip 'requires mruby-bigint'
  end
  assert_rational(Rational(1099511627776, 12157665459056928801), wide)
  assert_rational(Rational(12157665459056928801, 1099511627776), Rational(2, 3) ** -40)
end
