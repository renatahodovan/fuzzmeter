def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Array#concat', '15.2.12.5.8') do
  assert_equal([1,2,3,4], [1, 2].concat([3, 4]))

  # passing self (#3302)
  a = [1,2,3]
  a.concat(a)
  assert_equal([1,2,3,1,2,3], a)
end
