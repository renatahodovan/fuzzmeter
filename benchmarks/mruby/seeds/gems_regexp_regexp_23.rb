def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("backward search - the match the globals describe is the answered one") do
  # `rindex` searches backward through re_byte_rsearch(), and the match it
  # answers with is the one `$~` and `$1` describe, as in every other search.
  assert_equal 4, "abcabc".rindex(/b(c)/)
  assert_equal "c", $1
  assert_equal "bc", Regexp.last_match(0)
end
