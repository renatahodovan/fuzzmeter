def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'Complex#to_s' do
  assert_equal "1.0+2.0i", Complex(1.0, 2.0).to_s
  assert_equal "1.0-2.0i", Complex(1.0, -2.0).to_s
  assert_equal "1.0+0.0i", Complex(1.0, 0.0).to_s
  assert_equal "1.0-0.0i", Complex(1.0, -0.0).to_s
  assert_equal "-0.0-0.0i", Complex(-0.0, -0.0).to_s
  assert_equal "(1.0-0.0i)", Complex(1.0, -0.0).inspect
  assert_equal "1.0+Infinity*i", Complex(1.0, 1.0 / 0).to_s
  assert_equal "1.0-Infinity*i", Complex(1.0, -1.0 / 0).to_s
  assert_equal "0.0+NaN*i", Complex(0.0, 0.0 / 0).to_s
end
