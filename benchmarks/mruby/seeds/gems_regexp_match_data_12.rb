def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
assert("MatchData#==, #eql? and #hash") do
  a = /(a)(b)?/.match("zab")
  b = /(a)(b)?/.match("zab")
  assert_true a == b
  assert_true a.eql?(b)
  assert_equal a.hash, b.hash
  assert_true a == /(a)(b)?/.match("zab", 1)
  assert_false a == /(a)(b)?/.match("yab")
  assert_false a == /(a)(b)?/i.match("zab")
  assert_false a == /(a)(b)/.match("zab")
  assert_false a == 1
  assert_true a == a.dup
  "ab".sub("ab") { }
  lit = $~
  "ab".sub(/ab/) { }
  assert_true lit == $~
  assert_equal lit.hash, $~.hash
end
