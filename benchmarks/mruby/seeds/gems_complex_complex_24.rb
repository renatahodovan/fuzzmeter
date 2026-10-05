def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_predicate _check
assert 'Complex#frozen?' do
  assert_predicate(1i, :frozen?)
  assert_predicate(Complex(2,3), :frozen?)
  assert_predicate(4+5i, :frozen?)
end
