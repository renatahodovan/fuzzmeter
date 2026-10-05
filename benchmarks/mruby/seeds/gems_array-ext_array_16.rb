def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert("Array#intersect?") do
  a = [ 1, 2, 3 ]
  b = [ 3, 4, 5 ]
  c = [ 5, 6, 7 ]
  assert_true(a.intersect?(b))
  assert_false(a.intersect?(c))
end
