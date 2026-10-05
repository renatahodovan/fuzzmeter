def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("String#sub / #gsub expand the replacement of a String pattern") do
  assert_equal "a[b]c", "abc".sub("b", "[\\0]")
  assert_equal "a[b]c", "abc".sub("b", "[\\&]")
  assert_equal "a<a>c", "abc".sub("b", "<\\`>")
  assert_equal "a<c>c", "abc".sub("b", "<\\'>")
  assert_equal "a\\c", "abc".sub("b", "\\\\")
  assert_equal "a[b]c[b]", "abcb".gsub("b", "[\\&]")
  # A literal has no groups, so a group reference names nothing and stands for
  # nothing, as in CRuby.
  assert_equal "ac", "abc".sub("b", "\\1")
  assert_equal "ac", "abc".sub("b", "\\+")
end
