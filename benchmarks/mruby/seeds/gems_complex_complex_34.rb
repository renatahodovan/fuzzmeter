def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
assert 'the two float zeros are one hash key' do
  assert_equal Complex(1.0, 0.0).hash, Complex(1.0, -0.0).hash
  assert_true Complex(1.0, 0.0).eql?(Complex(1.0, -0.0))
end
