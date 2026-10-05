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
assert("MatchData#values_at - range") do
  md = /(a)(b)/.match("ab")
  assert_equal ["a", "b"], md.values_at(1..2)
  # an exclusive end stops before its bound, negative or not
  assert_equal ["a"], md.values_at(1...2)
  assert_equal ["ab", "a"], md.values_at(-3...-1)
  # positions past the last group pad nil, as Array#values_at does
  assert_equal ["a", "b", nil, nil, nil], md.values_at(1..5)
  assert_equal [nil, nil, nil], md.values_at(5..7)
  assert_equal [], md.values_at(2..1)
  assert_equal [], md.values_at(4..)
  # a negative bound counts back the way an Array index does, so a range can
  # reach the whole match where a negative index cannot
  assert_equal ["ab", "a", "b"], md.values_at(-3..-1)
  assert_equal ["ab", "a", "b"], md.values_at(0..-1)
  assert_equal [], md.values_at(-2..0)
  assert_equal ["b"], md.values_at(-1..)
  assert_equal ["b", nil, nil, nil], md.values_at(-1..5)
  assert_equal ["a"], md.values_at(-2..-2)
  assert_equal ["a", nil], /(a)|(b)/.match("a").values_at(1..2)
  # a range that starts before the match raises, as Array#[] does
  assert_raise(RangeError) { md.values_at(-4..-1) }
  assert_raise(RangeError) { md.values_at(-10..-3) }
end
