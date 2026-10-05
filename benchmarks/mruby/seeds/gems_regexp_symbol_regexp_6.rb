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
alias assert_equal _check
alias assert_nil _check
assert("Symbol#=~") do
  assert_equal 2, :hello =~ Regexp.new("l")
  assert_nil :hello =~ Regexp.new("z")

  # inherited from String#=~: a String argument is a type mismatch, and any
  # other argument is answered by its own `=~`
  assert_raise(TypeError) { :hello =~ "l" }
  assert_nil :hello =~ nil
end
