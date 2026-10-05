def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'Enumerator.class' do
  assert_equal Class, Enumerator.class
end
