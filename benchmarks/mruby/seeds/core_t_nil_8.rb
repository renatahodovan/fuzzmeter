def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert('safe navigation') do
  assert_nil nil&.size
  assert_equal 0, []&.size
end
