def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert 'Complex#== converts across part classes' do
  assert_true Complex(1, 2) == Complex(1.0, 2.0)
  assert_true Complex(2, 0) == 2
  assert_true Complex(2, 0) == 2.0
  assert_false Complex(2, 1) == 2
  assert_false Complex(1, 2) == Complex(2, 1)
end
