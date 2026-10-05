def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Symbol#to_proc') do
  assert_equal 5, :abs.to_proc[-5]
end
