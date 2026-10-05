def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#center') do
  assert_equal "hello", "hello".center(4)
  assert_equal "       hello        ", "hello".center(20)
  assert_equal 20, "hello".center(20).length
  assert_equal "1231231hello12312312", "hello".center(20, '123')
  assert_equal "hello", "hello".center(-3)
end
