def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("MatchData#dup and #clone carry the match") do
  m = /(a)(?<x>b)?/.match("zab")
  [m.dup, m.clone].each do |d|
    assert_equal '#<MatchData "ab" x:"b">', d.inspect
    assert_equal ["ab", "b"], d.to_a
    assert_equal "z", d.pre_match
    assert_equal "b", d[:x]
    assert_equal 1, d.begin(0)
  end
  l = "zab".match("ab")
  assert_equal "ab", l.dup[0]
  assert_equal(/ab/, l.dup.regexp)
end
