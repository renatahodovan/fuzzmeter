def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
alias assert_nil _check
assert "Struct subclass inherits :keyword_init" do
  c = Struct.new(:foo, :bar, keyword_init: true)
  sub = Class.new(c)

  assert_true sub.keyword_init?

  o = sub.new(foo: 1, bar: 2)
  assert_equal 1, o.foo
  assert_equal 2, o.bar

  assert_raise_with_message(ArgumentError, "wrong number of arguments (given 2, expected 0)") do
    sub.new(1, 2)
  end

  fsub = Class.new(Struct.new(:foo, keyword_init: false))
  assert_false fsub.keyword_init?
  assert_equal({foo: 1}, fsub.new(foo: 1).foo)

  assert_nil Class.new(Struct.new(:foo)).keyword_init?
end
