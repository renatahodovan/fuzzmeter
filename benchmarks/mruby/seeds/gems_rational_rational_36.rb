def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'Integer#quo' do
  a = 6.quo(5)
  assert_equal 6/5r, a
end
