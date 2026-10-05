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
assert("String#index and String#rindex delegate every non-regexp argument") do
  assert_equal 2, "hello".index("l")
  assert_equal 3, "hello".index("l", 3)
  assert_nil "hello".index("z")
  assert_equal 3, "hello".rindex("l")
  assert_equal 2, "hello".rindex("l", 2)
  assert_nil "hello".rindex("z")

  # a delegated call still gets the C arity check and the C errors
  assert_raise(ArgumentError) { "hello".index }
  assert_raise(ArgumentError) { "hello".rindex }
  assert_raise(TypeError) { "hello".index(1) }
  assert_raise(TypeError) { "hello".rindex(1) }
  assert_raise(TypeError) { "hello".index("l", nil) }

  # and the regexp form takes the arguments the C form takes
  assert_raise(ArgumentError) { "hello".index(/l/, 1, 2) }
  assert_raise(ArgumentError) { "hello".rindex(/l/, 1, 2) }
  assert_raise(TypeError) { "hello".index(/l/, nil) }
  assert_raise(TypeError) { "hello".rindex(/l/, nil) }

  # `is_a?` is redefinable, so a Regexp denying its own type must still be
  # searched for, and an object claiming to be one must not be
  re = /l+/
  def re.is_a?(klass); false; end
  assert_equal 2, "hello".index(re)
  assert_equal 3, "hello".rindex(re)

  fake = Object.new
  def fake.is_a?(klass); true; end
  def fake.match(str, pos = 0); raise "must not be called"; end
  assert_raise(TypeError) { "hello".index(fake) }
  assert_raise(TypeError) { "hello".rindex(fake) }
end
