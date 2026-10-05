def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
class SubArray < Array
end
assert('SubArray.[]') do
  a = SubArray[1, 2, 3]
  assert_equal(SubArray, a.class)
end
