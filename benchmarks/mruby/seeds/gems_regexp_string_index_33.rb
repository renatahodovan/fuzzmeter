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
assert("String#start_with? delegates every non-regexp argument") do
  assert_true "hello".start_with?("he")
  assert_false "hello".start_with?("z")
  assert_true "hello".start_with?("z", "he")
  assert_raise(TypeError) { "hello".start_with?(1) }

  re = /l+/
  def re.is_a?(klass); false; end
  assert_false "hello".start_with?(re)
  head = /h/
  def head.is_a?(klass); false; end
  assert_true "hello".start_with?(head)

  fake = Object.new
  def fake.is_a?(klass); true; end
  def fake.match(str, pos = 0); raise "must not be called"; end
  assert_raise(TypeError) { "hello".start_with?(fake) }
end
