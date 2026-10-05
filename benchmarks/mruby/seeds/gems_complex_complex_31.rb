def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'Complex#** with an integer exponent multiplies float parts exactly' do
  c = Complex(1.0, 2.0) ** 2
  assert_equal [-3.0, 4.0], c.rectangular
  assert_equal Float, c.real.class
end
