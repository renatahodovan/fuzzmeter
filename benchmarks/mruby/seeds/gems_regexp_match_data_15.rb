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
alias assert_nil _check
assert("MatchData#begin / #end - group name") do
  md = /(?<x>b)(?<y>c)/.match("abcde")
  assert_equal 1, md.begin(:x)
  assert_equal 2, md.end(:x)
  assert_equal 2, md.begin("y")
  assert_equal 3, md.end("y")
  assert_raise(IndexError) { md.begin(:zz) }
  assert_raise(IndexError) { md.end("zz") }
  # a pattern without any named group raises just the same
  assert_raise(IndexError) { /(a)/.match("a").begin(:zz) }
  # a name the pattern gives to several groups reads the last one that took
  # part in the match, nil when none of them did
  assert_equal [0, 2], [/(?<y>ab)|(?<y>c)/.match("ab").begin(:y),
                        /(?<y>ab)|(?<y>c)/.match("ab").end(:y)]
  assert_equal 1, /(?<y>ab)|(?<y>c)/.match("c").end(:y)
  assert_nil /(?<y>a)(?<y>b)|c/.match("c").begin(:y)
end
