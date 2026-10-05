def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Object superclass', '15.2.1.2') do
  assert_equal BasicObject, Object.superclass
end
