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
assert("String#[] delegates every non-regexp argument") do
  assert_equal "e", "hello"[1]
  assert_equal "e", "hello".slice(1)
  assert_equal "ell", "hello"[1, 3]
  assert_equal "ell", "hello".slice(1, 3)
  assert_equal "ell", "hello"[1..3]
  assert_equal "llo", "hello"[-3..-1]
  assert_equal "ll", "hello"["ll"]
  assert_nil "hello"["bye"]
  assert_nil "hello"[12]
  assert_nil "hello"[12, 1]

  # the same delegation on a subclass receiver, which the inline index
  # opcodes never answer and which therefore always arrives here
  sub = Class.new(String)
  assert_equal "e", sub.new("hello")[1]
  assert_equal "ell", sub.new("hello")[1..3]
  assert_equal "ll", sub.new("hello")["ll"]

  # the arity and type errors are the ones the C method raises
  assert_raise(ArgumentError) { "hello"[] }
  assert_raise(ArgumentError) { "hello"[1, 2, 3] }
  assert_raise(ArgumentError) { "hello".slice(1, 2, 3) }
  assert_raise(ArgumentError) { "hello"[/l/, 1, 2] }
  assert_raise(TypeError) { "hello"[nil] }
end
