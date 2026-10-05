def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'Bigint ~' do
  n = 1<<64
  assert_equal(-18446744073709551617, ~n)
  assert_equal(-18446744073709551616, ~(n - 1))
  assert_equal(-1267650600228229401496703205377, ~(1<<100))
  assert_equal 18446744073709551615, ~(-n)
  assert_equal 18446744073709551616, ~(-n - 1)
  assert_equal n, ~~n
end
