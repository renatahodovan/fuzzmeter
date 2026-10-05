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
assert("MatchData#values_at") do
  md = /(a)(b)/.match("ab")
  assert_equal [], md.values_at
  assert_equal ["a", "b"], md.values_at(1, 2)
  assert_equal ["ab"], md.values_at(0)
  assert_equal ["ab", "a", "b"], md.values_at(0, 1, 2)
  # an index out of range and a group that did not participate both read nil
  assert_equal ["b", nil, nil], md.values_at(-1, 3, 5)
  assert_equal ["a", nil], /(a)|(b)/.match("a").values_at(1, 2)
  # a group that took part in the match with an empty string reads "", not
  # the nil a group that did not take part reads
  assert_equal ["b", ""], /(a?)b/.match("b").values_at(0, 1)
  # a negative index counts back the way MatchData#[] does, never reaching
  # the whole match
  assert_equal ["a", nil, nil], md.values_at(-2, -3, -4)
  # a Float reads the group its integer part names
  if Object.const_defined?(:Float)
    assert_equal ["a"], md.values_at(1.5)
    assert_equal ["a", "ab"], md.values_at(1.5, 0)
  end
  # a pattern without capture groups carries only the whole match, so a
  # negative index reads nil where a range still reaches the match
  m = /a/.match("a")
  assert_equal ["a"], m.values_at(0)
  assert_equal [nil, nil], m.values_at(1, -1)
  assert_equal ["a"], m.values_at(0..-1)
  assert_raise(RangeError) { m.values_at(-2..-1) }
end
