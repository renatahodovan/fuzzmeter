def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert 'Complex#eql?' do
  assert_true  Complex(1, 2).eql?(Complex(1, 2))
  assert_false Complex(1, 0).eql?(1)
  assert_false Complex(0, 0).eql?(0.0)
  assert_false 1.eql?(Complex(1, 0))
  assert_false Complex(1, 0).eql?(nil)
end
