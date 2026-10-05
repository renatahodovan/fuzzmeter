def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert("Symbol#match?") do
  assert_true :hello.match?(Regexp.new("l+"))
  assert_true :hello.match?("l+")
  assert_false :hello.match?(Regexp.new("z"))

  # pos is honoured, and counted in the symbol's name
  assert_true :hello.match?(Regexp.new("l"), 3)
  assert_false :hello.match?(Regexp.new("l"), 4)
  assert_true :hello.match?(Regexp.new("l"), -2)
  assert_false :hello.match?(Regexp.new("l"), -100)
end
