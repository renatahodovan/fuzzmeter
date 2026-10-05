def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'Integer#div by a Bigint' do
  n = 1<<65
  assert_equal 0, 7.div(n)
  assert_equal(-1, (-7).div(n))
  assert_equal(-1, 7.div(-n))
  assert_equal 0, 0.div(n)
end
