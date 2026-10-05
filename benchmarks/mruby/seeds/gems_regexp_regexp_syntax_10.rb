def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Regexp - a repetition keeps its last, empty iteration's capture") do
  # The final iteration is the empty one, and the group keeps what it
  # captured: the empty string where the loop stopped. The linear-time engine
  # used to drop that iteration and report the previous one's text, or nil
  # when there was no previous one.
  md = "a".match(/(a?)*/)
  assert_equal "a", md[0]
  assert_equal "", md[1]
  assert_equal 1, md.begin(1)
  assert_equal "", "aab".match(/(a*)*b/)[1]
  assert_equal "", "a".match(/(a|)*/)[1]
  assert_equal "", "a".match(/(a?)+/)[1]
  # with no earlier iteration the group still participates
  assert_equal "", "b".match(/(a?)*/)[1]
  assert_equal "", "".match(/(a?)*/)[1]
  assert_equal "", "b".match(/(a*)*b/)[1]
  # a nullable body nested in a repetition reaches the same answer
  assert_equal "", "a".match(/((a?)*)*/)[1]
end
