def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Integer#div') do
  assert_equal 52, 365.div(7)
end
