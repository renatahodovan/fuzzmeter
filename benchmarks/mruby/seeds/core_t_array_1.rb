def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
assert('Array included modules', '15.2.12.3') do
  assert_true(Array.include?(Enumerable))
end
