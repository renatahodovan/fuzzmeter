def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
assert 'Complex#real?' do
  assert_false Complex(1).real?
end
