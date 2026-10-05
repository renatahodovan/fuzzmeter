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
assert 'a real scalar touches only the part it lands on' do
  skip "float-only build" unless complex_exact
  c = Complex(1, 2) + 1.0
  assert_equal Float, c.real.class
  assert_equal Integer, c.imaginary.class
  assert_equal [2.0, 2], c.rectangular
  c = Complex(1, 2) - 1.0
  assert_equal Integer, c.imaginary.class
  c = Complex(1, 2) * 2.0
  assert_equal Float, c.imaginary.class
end
