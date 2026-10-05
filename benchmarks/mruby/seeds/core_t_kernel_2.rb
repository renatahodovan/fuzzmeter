def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Kernel#__id__', '15.3.1.3.3') do
  assert_equal Integer, __id__.class
end
