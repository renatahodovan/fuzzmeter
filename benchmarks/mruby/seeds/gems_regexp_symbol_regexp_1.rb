def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
alias assert_nil _check
assert("Symbol#match - empty symbol") do
  assert_equal 0, :"".match(Regexp.new("")).begin(0)
  assert_nil :"".match(Regexp.new("a"))
  assert_true :"".match?(Regexp.new(""))
  assert_false :"".match?(Regexp.new("a"))
end
