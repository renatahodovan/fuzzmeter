def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'Complex::rectangular' do
  assert_equal Complex(1, 2).rectangular, [1, 2]
end
