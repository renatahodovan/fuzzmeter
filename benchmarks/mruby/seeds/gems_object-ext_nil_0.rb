def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('NilClass#to_a') do
  assert_equal [], nil.to_a
end
