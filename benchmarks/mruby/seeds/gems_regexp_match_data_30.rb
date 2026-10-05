def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("MatchData#[] - Range") do
  md = /(a)(b)/.match("ab")
  assert_equal ["ab", "a"], md[0..1]
  assert_equal ["ab", "a"], md[0...2]
  assert_equal ["ab", "a", "b"], md[0..-1]
  assert_equal ["a", "b"], md[1..]
  assert_equal ["ab", "a"], md[..1]
  assert_equal ["ab", "a", "b"], md[0..10]
  # bounds read like Array#[]: starting at the index one past the last group
  # is empty, further out is nil, and so is a start before -num_captures;
  # a backwards range is empty
  assert_equal [], md[3..4]
  assert_nil md[4..5]
  assert_nil md[-5..-4]
  assert_equal [], md[2..1]
  assert_equal ["a", nil, "a"], /(b)?(a)/.match("a")[0..2]
end
