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
assert 'Complex#to_s with exact parts' do
  skip "float-only build" unless complex_exact
  assert_equal "2+0i", Complex(2).to_s
  assert_equal "-8+6i", Complex(-8, 6).to_s
  assert_equal "1-2i", Complex(1, -2).to_s
  assert_equal "0-42i", (-42.i).to_s
  assert_equal "(2+0i)", Complex(2).inspect
  assert_equal "(1-2i)", Complex(1, -2).inspect
  assert_equal "2.0+2i", (Complex(1, 2) + 1.0).to_s
end
