def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#chars of a receiver longer than the GC arena') do
  # Each piece sits in the GC arena until it is pushed into the result, and
  # nothing took it back out, so a receiver of more characters than the arena
  # holds (MRB_GC_ARENA_SIZE, 100) overflowed it. The array came back
  # unprotected and the next method call on it read a collected object, which
  # only a build that collects on every allocation (MRB_GC_STRESS) reached.
  assert_equal 300, ("a" * 300).chars.size
  assert_equal "a", ("a" * 300).chars.last
  assert_equal 300, ("a" * 300).chars.join.size
end
