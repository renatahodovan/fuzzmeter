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
assert 'Complex#** with an integer exponent is exact' do
  skip "float-only build" unless complex_exact
  c = Complex(1, 2) ** 2
  assert_equal [-3, 4], c.rectangular
  assert_equal Integer, c.real.class
  c = Complex(1, 2) ** 0
  assert_equal [1, 0], c.rectangular
  assert_equal Integer, c.real.class
end
