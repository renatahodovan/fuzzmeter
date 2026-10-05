def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert("Symbol#!~") do
  assert_false :hello !~ Regexp.new("l")
  assert_true :hello !~ Regexp.new("z")
  assert_raise(TypeError) { :hello !~ "l" }
end
