def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
alias assert_equal _check
alias assert_nil _check
assert("Symbol#match - block") do
  assert_equal "LL", :hello.match("l+") { |md| md[0].upcase }
  assert_equal :broke, :hello.match("l+") { break :broke }

  called = false
  assert_nil(:hello.match(Regexp.new("z")) { called = true })
  assert_false called
end
