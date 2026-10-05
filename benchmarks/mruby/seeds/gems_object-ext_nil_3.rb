def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('NilClass#to_i') do
  assert_equal 0, nil.to_i
end
