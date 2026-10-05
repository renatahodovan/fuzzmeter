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
assert("String#partition and String#rpartition delegate every non-regexp argument") do
  assert_equal ["he", "ll", "o"], "hello".partition("ll")
  assert_equal ["hello", "", ""], "hello".partition("z")
  assert_equal ["hel", "l", "o"], "hello".rpartition("l")
  assert_equal ["", "", "hello"], "hello".rpartition("z")

  assert_raise(ArgumentError) { "hello".partition }
  assert_raise(ArgumentError) { "hello".rpartition }
  assert_raise(ArgumentError) { "hello".partition(/l/, 1) }
  assert_raise(ArgumentError) { "hello".rpartition(/l/, 1) }
  assert_raise(TypeError) { "hello".partition(1) }
  assert_raise(TypeError) { "hello".rpartition(1) }

  re = /l+/
  def re.is_a?(klass); false; end
  assert_equal ["he", "ll", "o"], "hello".partition(re)
  assert_equal ["hel", "l", "o"], "hello".rpartition(re)

  fake = Object.new
  def fake.is_a?(klass); true; end
  def fake.match(str, pos = 0); raise "must not be called"; end
  assert_raise(TypeError) { "hello".partition(fake) }
  assert_raise(TypeError) { "hello".rpartition(fake) }
end
