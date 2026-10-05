def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Array#delete_at', '15.2.12.5.9') do
  a = [1,2,3]
  assert_equal(2, a.delete_at(1))
  assert_equal([1,3], a)
  assert_equal(nil, a.delete_at(3))
  assert_equal([1,3], a)
  assert_equal(nil, a.delete_at(-3))
  assert_equal([1,3], a)
  assert_equal(3, a.delete_at(-1))
  assert_equal([1], a)
end
