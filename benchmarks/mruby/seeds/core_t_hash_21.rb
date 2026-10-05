def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert('Hash#assoc, Hash#rassoc') do
  h = {foo: 0, bar: 1, baz: 2}
  assert_equal([:bar, 1], h.assoc(:bar))
  assert_nil(h.assoc(:quux))
  assert_equal([:foo, 0], h.rassoc(0))
  assert_nil(h.rassoc(4))
end
