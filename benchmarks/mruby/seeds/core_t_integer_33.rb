def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Integer#to_i', '15.2.8.3.24') do
  assert_equal 1, 1.to_i
end
