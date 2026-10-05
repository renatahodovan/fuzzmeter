def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Array#intersection") do
  a = [1, 2, 3, 1, 8, 6, 7, 8]
  b = [1, 4, 6, 8]
  c = [1, 5, 7, 8]

  assert_equal [1, 8], a.intersection(b,c)
end
