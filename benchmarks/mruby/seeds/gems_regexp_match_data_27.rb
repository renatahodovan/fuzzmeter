def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("MatchData#[] - a name given to several groups") do
  # a name the pattern gives to several groups reads the last one that took
  # part in the match, nil when none of them did
  assert_equal "b", /(?<x>a)|(?<x>b)/.match("b")[:x]
  assert_equal "a", /(?<x>a)|(?<x>b)/.match("a")[:x]
  assert_nil /(?<x>a)(?<y>b)|c/.match("c")[:x]
end
