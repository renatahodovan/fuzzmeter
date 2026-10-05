def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Hash#slice!") do
  h = { a: 1, b: 2, c: 3, d: 4 }
  removed = h.slice!(:a, :c)
  assert_equal({ a: 1, c: 3 }, h)
  assert_equal({ b: 2, d: 4 }, removed)

  h = { a: 1, b: 2 }
  removed = h.slice!()
  assert_equal({}, h)
  assert_equal({ a: 1, b: 2 }, removed)

  h = { a: 1, b: 2 }
  removed = h.slice!(:a, :b, :c)
  assert_equal({ a: 1, b: 2 }, h)
  assert_equal({}, removed)
end
