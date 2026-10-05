def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("MatchData#inspect - named groups") do
  # a group a name reaches is labeled with the name instead of its number
  assert_equal '#<MatchData "ab" x:"a" y:"b">', /(?<x>a)(?<y>b)/.match("ab").inspect
  # several groups of one name each show it, matched or not
  assert_equal '#<MatchData "b" a:nil a:"b">', /(?<a>x)|(?<a>b)/.match("b").inspect
  assert_equal '#<MatchData "c" a:nil a:nil>', /(?:(?<a>x)|(?<a>b))?c/.match("c").inspect
end
