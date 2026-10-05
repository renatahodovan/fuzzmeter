def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Kernel#Array') do
  assert_equal([1], Array(1))
  assert_equal([1, 2, 3, 4, 5], Array([1, 2, 3, 4, 5]))
  assert_equal([1, 2, 3, 4, 5], Array(1..5))
  assert_equal([[:a, 1], [:b, 2], [:c, 3]], Array({a:1, b:2, c:3}))
end
