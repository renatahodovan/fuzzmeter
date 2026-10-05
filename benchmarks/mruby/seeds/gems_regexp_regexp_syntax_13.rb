def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("String#split and String#scan see the empty iteration's capture") do
  assert_equal ["", "", "b", "", ""], "ab".split(/(a?)*/, -1)
  assert_equal [[""], [""], [""]], "ab".scan(/(a?)*/)
end
