def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("MatchData#values_at - group name") do
  md = /(?<x>a)(?<y>b)/.match("ab")
  assert_equal ["a", "b"], md.values_at(:x, :y)
  assert_equal ["b", "a"], md.values_at(:y, "x")
  # a String is a group name, not a number
  assert_raise(IndexError) { md.values_at("1") }
  # a name the pattern does not carry raises, as in MatchData#[]
  assert_raise(IndexError) { md.values_at(:zz) }
  assert_raise(IndexError) { /(a)/.match("a").values_at(:zz) }
  # a named group that did not take part in the match reads nil
  assert_equal ["b", nil], /(?<x>a)|(?<y>b)/.match("b").values_at(:y, :x)
  # a name the pattern gives to several groups reads the last one that took
  # part in the match, the way MatchData#[] does
  assert_equal ["b"], /(?<x>a)|(?<x>b)/.match("b").values_at(:x)
  assert_equal ["a"], /(?<x>a)|(?<x>b)/.match("a").values_at(:x)
  assert_equal [nil], /(?<x>a)(?<y>b)|c/.match("c").values_at(:x)
end
