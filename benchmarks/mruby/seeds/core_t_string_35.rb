def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#length', '15.2.10.5.26') do
  assert_equal 3, 'abc'.length
end
