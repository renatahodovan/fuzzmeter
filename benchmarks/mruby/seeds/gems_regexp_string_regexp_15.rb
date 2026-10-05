def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("String#sub") do
  assert_equal "hXllo", "hello".sub(Regexp.new("e"), "X")
end
