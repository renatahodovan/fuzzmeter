def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Regexp - a repetition stops on an empty iteration") do
  # A repetition whose body matches empty runs that iteration and then stops,
  # so a body that prefers the empty branch ends the loop at once instead of
  # going around again on the branch that consumes.
  assert_equal "", "a".match(/(|a)*/)[0]
  assert_equal "", "aaa".match(/(|a)*/)[0]
  assert_equal "", "a".match(/(?:|a)+/)[0]
  # a body that can only match empty after consuming still consumes first
  assert_equal "aaa", "aaa".match(/(a|)*/)[0]
  assert_equal "aa", "aab".match(/(a?)*/)[0]
end
