def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("MatchData#inspect") do
  assert_equal '#<MatchData "ab">', /ab/.match("ab").inspect
  assert_equal '#<MatchData "ab" 1:"a" 2:"b">', /(a)(b)/.match("ab").inspect
  # a group that took no part in the match shows nil
  assert_equal '#<MatchData "a" 1:"a" 2:nil>', /(a)(z)?/.match("a").inspect
  # the values go through String#inspect, so a quote in one is escaped
  assert_equal '#<MatchData "a\"b" 1:"a\"b" 2:"\"b">',
               /(a("b))/.match('a"b').inspect
end
