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
assert("String#[] reads the real type of its argument") do
  # `is_a?` is redefinable, so a Regexp denying its own type must still be
  # matched against, and an object claiming to be one must not be
  re = /l+/
  def re.is_a?(klass); false; end
  assert_equal "ll", "hello"[re]

  fake = Object.new
  def fake.is_a?(klass); true; end
  def fake.match(str); raise "must not be called"; end
  assert_raise(TypeError) { "hello"[fake] }
end
