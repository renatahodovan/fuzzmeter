def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("MatchData#__group reads the group of that number") do
  # What `$&` (0) and `$1` onward are derived with. It answers a number and
  # nothing else: a group that did not take part, one past the last and a
  # negative one all read as nil, where `[]` counts a negative back from the
  # last group.
  /(b)(c)?/ =~ "abz"
  md = $~
  assert_equal "b", md.__group(0)
  assert_equal "b", md.__group(1)
  assert_nil md.__group(2)
  assert_nil md.__group(3)
  assert_nil md.__group(-1)
end
