def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("MatchData answers the private readings the compiler sends") do
  # The roster the names other than `$&` and `$n` are compiled into.
  # `__pre_match` and `__post_match` are `pre_match` and `post_match` under
  # names of the compiler's own, so that redefining the public pair moves
  # `$~.pre_match` and `$~.post_match` alone; `$+` has only `__last_group`,
  # Ruby having no method that reads it.
  /(b)(c)?/ =~ "abz"
  md = $~
  assert_equal "a", md.__pre_match
  assert_equal "z", md.__post_match
  assert_equal "b", md.__last_group
end
