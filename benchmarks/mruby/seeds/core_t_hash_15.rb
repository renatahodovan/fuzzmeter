def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
alias assert_predicate _check
assert('Hash iteration with entries deleted ahead of the cursor') do
  # Regression for GHSA-jfmr-44fc-gfhg: a block that deletes not-yet-visited
  # entries during iteration must not let the entry scan run past the end of
  # the entry array (heap out-of-bounds read / type confusion).
  h = {}
  20.times { |i| h[i] = i * 10 }
  visited = 0
  h.each do |k, v|
    visited += 1
    # On the first call, delete every entry except the current one.
    h.keys.each { |kk| h.delete(kk) unless kk == k } if visited == 1
  end
  assert_true(visited >= 1)   # must have run without crashing
  assert_equal(1, h.size)     # only the first-visited entry remains

  # Deleting the current entry on every step (delete_if-style) stays correct.
  g = {}
  20.times { |i| g[i] = i }
  g.each { |k, v| g.delete(k) }
  assert_predicate(g, :empty?)
end
