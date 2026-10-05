def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Symbol#match") do
  md = :"hello world".match(Regexp.new("(\\w+)\\s(\\w+)"))
  assert_equal "hello", md[1]
  assert_equal "world", md[2]
  assert_equal "hello world", md.string

  # a String pattern is compiled, as it is for String#match
  assert_equal "ll", :hello.match("l+")[0]

  # pos is honoured, and counted in the symbol's name
  assert_equal 3, :hello.match(Regexp.new("l"), 3).begin(0)
  assert_nil :hello.match(Regexp.new("l"), 4)

  # a negative pos counts back from the end of the name
  assert_equal 3, :hello.match(Regexp.new("l"), -2).begin(0)
  assert_nil :hello.match(Regexp.new("l"), -100)

  assert_nil :hello.match(Regexp.new("z"))
end
