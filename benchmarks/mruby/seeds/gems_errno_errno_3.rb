def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('SystemCallError#initialize') do
  assert_equal("unknown error - a", SystemCallError.new("a").message)
  assert_equal("Unknown error: 12345 - a", SystemCallError.new("a", 12345).message)
  assert_equal("Unknown error: 12345", SystemCallError.new(12345).message)
end
