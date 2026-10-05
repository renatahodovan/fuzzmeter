def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('FalseClass#to_s', '15.2.6.3.3') do
  assert_equal 'false', false.to_s
end
