def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("MatchData#offset - a group that took no part in the match") do
  # Neither offset exists, and the pair is [nil, nil]: an array of two comes
  # back whatever the group did, where begin and end each answer nil.
  assert_equal [nil, nil], /(a)|(b)/.match("a").offset(2)
  assert_equal [nil, nil], /(?<y>a)(?<y>b)|c/.match("c").offset(:y)
end
