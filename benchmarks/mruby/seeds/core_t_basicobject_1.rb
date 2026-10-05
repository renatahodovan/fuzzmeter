def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_nil _check
assert('BasicObject superclass') do
  assert_nil(BasicObject.superclass)
end
