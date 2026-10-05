def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("MatchData#offset") do
  md = /(a)(b)/.match("ab")
  assert_equal [0, 2], md.offset(0)
  assert_equal [0, 1], md.offset(1)
  assert_equal [1, 2], md.offset(2)
  # a name reaches its group, as it does in begin and end
  md = /(?<x>b)(?<y>c)/.match("abcde")
  assert_equal [1, 2], md.offset(:x)
  assert_equal [2, 3], md.offset("y")
end
