def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_operator _check
alias assert_not_operator _check
def assert_equal_rational(exp, o1, o2)
  assert "assert_equal_rational" do
    if exp
      assert_operator(o1, :==, o2)
      assert_not_operator(o1, :!=, o2)
    else
      assert_not_operator(o1, :==, o2)
      assert_operator(o1, :!=, o2)
    end
  end
end
RATIONAL_FLOAT = Object.const_defined?(:Float)
assert 'Rational#==, Rational#!=' do
  assert_equal_rational(true, Rational(1,1), Rational(1))
  assert_equal_rational(true, Rational(-1,1), -1r)
  if RATIONAL_FLOAT
    assert_equal_rational(true, Rational(13,4), 3.25)
    assert_equal_rational(true, Rational(13,3.25), Rational(4,1))
  end
  assert_equal_rational(true, Rational(-3,-4), Rational(3,4))
  assert_equal_rational(true, Rational(-4,5), Rational(4,-5))
  assert_equal_rational(true, Rational(4,2), 2)
  assert_equal_rational(true, Rational(-4,2), -2)
  assert_equal_rational(true, Rational(4,-2), -2)
  if RATIONAL_FLOAT
    assert_equal_rational(true, Rational(4,2), 2.0)
    assert_equal_rational(true, Rational(-4,2), -2.0)
    assert_equal_rational(true, Rational(4,-2), -2.0)
  end
  assert_equal_rational(true, Rational(8,6), Rational(4,3))
  assert_equal_rational(false, Rational(13,4), 3)
  if RATIONAL_FLOAT
    assert_equal_rational(false, Rational(13,4), 3.3)
  end
  assert_equal_rational(false, Rational(2,1), 1r)
  assert_equal_rational(false, Rational(1), nil)
  assert_equal_rational(false, Rational(1), '')
end
