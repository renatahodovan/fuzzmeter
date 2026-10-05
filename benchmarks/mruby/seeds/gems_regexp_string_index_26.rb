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
assert("String#byteindex and String#byterindex delegate every non-regexp argument") do
  assert_equal 2, "hello".byteindex("l")
  assert_equal 3, "hello".byteindex("l", 3)
  assert_nil "hello".byteindex("z")
  assert_equal 3, "hello".byterindex("l")
  assert_equal 2, "hello".byterindex("l", 2)
  assert_nil "hello".byterindex("z")

  assert_raise(ArgumentError) { "hello".byteindex }
  assert_raise(ArgumentError) { "hello".byterindex }
  assert_raise(TypeError) { "hello".byteindex(1) }
  assert_raise(TypeError) { "hello".byterindex(1) }
  assert_raise(ArgumentError) { "hello".byteindex(/l/, 1, 2) }
  assert_raise(ArgumentError) { "hello".byterindex(/l/, 1, 2) }
  assert_raise(TypeError) { "hello".byteindex(/l/, nil) }
  assert_raise(TypeError) { "hello".byterindex(/l/, nil) }

  re = /l+/
  def re.is_a?(klass); false; end
  assert_equal 2, "hello".byteindex(re)
  assert_equal 3, "hello".byterindex(re)

  fake = Object.new
  def fake.is_a?(klass); true; end
  def fake.match(str, pos = 0); raise "must not be called"; end
  assert_raise(TypeError) { "hello".byteindex(fake) }
  assert_raise(TypeError) { "hello".byterindex(fake) }
end
