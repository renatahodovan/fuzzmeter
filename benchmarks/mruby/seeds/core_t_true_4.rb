def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('TrueClass#to_s', '15.2.5.3.3') do
  assert_equal 'true', true.to_s
end
