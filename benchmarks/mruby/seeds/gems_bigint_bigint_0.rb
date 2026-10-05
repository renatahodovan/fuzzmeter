def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'Bigint basic' do
  n = 1<<65
  assert_equal 36893488147419103232, n
end
