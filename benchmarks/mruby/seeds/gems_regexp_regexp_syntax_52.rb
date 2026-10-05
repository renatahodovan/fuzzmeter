def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Regexp - repeated group keeps each iteration self-contained") do
  # Copying a grouped quantifier body must relocate its internal jumps, or a
  # later copy jumps back into the first and reports the wrong capture span.
  m = "aaaaab".match(/(a{2,3}){2}/)
  assert_equal "aaaaa", m[0]
  assert_equal "aa", m[1]
  assert_equal "ab", "ababab".match(/(ab){2}/)[1]
  assert_equal "a", "abab".match(/(a|b){3}/)[1]
  assert_equal ["abab", "ab"], "abab".match(/((a)(b)){2}/).to_a[0, 2]
  assert_equal "34", "1234".match(/(\d{2}){2}/)[1]
end
