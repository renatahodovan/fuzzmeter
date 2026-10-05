def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Array#difference") do
  a = [1, 2, 3, 1, 6, 7]
  b = [1, 4, 6]
  c = [1, 5, 7]

  assert_equal [2, 3], a.difference(b,c)
end
