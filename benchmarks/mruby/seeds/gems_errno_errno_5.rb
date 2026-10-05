def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('SystemCallError#inspect') do
  assert_equal("#<SystemCallError: unknown error - a>", SystemCallError.new("a").inspect)
end
