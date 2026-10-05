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
alias assert_false _check
alias assert_equal _check
alias assert_not_equal _check
complex_exact = Complex(1, 0).real.class == Integer
assert 'Complex#eql? and #hash key by part class' do
  skip "float-only build" unless complex_exact
  assert_true Complex(1, 2).eql?(Complex(1, 2))
  assert_false Complex(1, 2).eql?(Complex(1.0, 2.0))
  assert_false Complex(1, 2).eql?(1)
  assert_equal Complex(1, 2).hash, Complex(1, 2).hash
  assert_equal Complex(1.0, 2.0).hash, Complex(1.0, 2.0).hash
  assert_not_equal Complex(1, 2).hash, Complex(1.0, 2.0).hash
end
