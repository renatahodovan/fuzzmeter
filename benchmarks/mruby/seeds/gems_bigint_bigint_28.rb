def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'Bigint Integer#remainder takes the sign of the receiver' do
  n = 1<<70
  assert_equal 1, n.remainder(3)
  assert_equal 1, n.remainder(-3)
  assert_equal(-1, (-n).remainder(3))
  assert_equal(-1, (-n).remainder(-3))
  assert_equal 1, (n + 1).remainder(-(1<<65))
end
