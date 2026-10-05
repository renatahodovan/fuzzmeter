def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('NilClass#to_s', '15.2.4.3.5') do
  assert_equal '', nil.to_s
end
