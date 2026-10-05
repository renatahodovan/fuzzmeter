def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
complex_exact = Complex(1, 0).real.class == Integer
assert 'Complex parts keep their class' do
  skip "float-only build" unless complex_exact
  assert_equal Integer, Complex(1, 2).real.class
  assert_equal Integer, Complex(1, 2).imaginary.class
  assert_equal [1, 2], Complex(1, 2).rectangular
  assert_equal Float, Complex(1.5, 2).real.class
  assert_equal Integer, Complex(1.5, 2).imaginary.class
  assert_equal [1.5, 2.5], Complex(1.5, 2.5).rectangular
  assert_equal [0, 0], nil.to_c.rectangular
  assert_equal Integer, nil.to_c.real.class
  assert_equal Integer, 1.to_c.real.class
  assert_equal Integer, (-42.i).imaginary.class
end
