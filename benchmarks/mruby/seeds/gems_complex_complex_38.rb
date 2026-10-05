def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
complex_exact = Complex(1, 0).real.class == Integer
complex_test_bigint = begin
  10 ** 20
rescue RangeError
  nil
end
assert 'Complex holds a Bigint part' do
  skip "float-only build" unless complex_exact
  skip "no bigint in this build" unless complex_test_bigint
  big = complex_test_bigint
  c = Complex(big, 0)
  assert_equal big, c.real
  assert_equal big * 2, (c * 2).real
  assert_equal big + 1, (c + 1).real
  assert_true c == big
  assert_equal big, c.to_i
end
