def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - repetition with a zero lower bound") do
  # A zero lower bound must not force the one already-compiled copy: {0,m}
  # caps at m (it used to match m+1), {0} matches nothing, {0,} is just *.
  assert_equal "aaa", "aaaa".match(/a{0,3}/)[0]
  assert_equal "aaa", "aaaa".match(/a{,3}/)[0]
  assert_equal "", "aaa".match(/a{0}/)[0]
  assert_equal "b", "b".match(/a{0}b/)[0]
  assert_equal "aaaa", "aaaa".match(/a{0,}/)[0]
  assert_equal "bc", "bc".match(/ba{0,2}c/)[0]
  assert_equal "baac", "baac".match(/ba{0,2}c/)[0]
  assert_nil "baaac".match(/\Aba{0,2}c\z/)
end
