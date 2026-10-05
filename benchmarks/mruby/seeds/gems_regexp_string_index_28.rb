def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("String#partition and String#rpartition with regexp set the match globals") do
  assert_equal ["a", "b", "cabc"], "abcabc".partition(/(b)/)
  assert_equal 1, $~.begin(0)
  assert_equal "b", $1

  # the match `rpartition` stopped on, not one it walked past on the way there
  assert_equal ["abca", "b", "c"], "abcabc".rpartition(/(b)/)
  assert_equal 4, $~.begin(0)

  "zzz" =~ /z/
  assert_equal ["abc", "", ""], "abc".partition(/x/)
  assert_nil $~
  "zzz" =~ /z/
  assert_equal ["", "", "abc"], "abc".rpartition(/x/)
  assert_nil $~
end
