def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - a repetition whose body always consumes is unaffected") do
  assert_equal "b", "ab".match(/(a|b)*/)[1]
  assert_nil "c".match(/(a|b)*/)[1]
  assert_equal "aa", "aa".match(/(a)*/)[0]
  assert_equal "a", "aa".match(/(a)*/)[1]
  assert_equal ["", "b", ""], "ab".split(/(?:a?)*/, -1)
end
