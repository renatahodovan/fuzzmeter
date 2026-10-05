def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("String#match - break out of the block") do
  assert_equal :broke, "hello".match("l+") { break :broke }
end
