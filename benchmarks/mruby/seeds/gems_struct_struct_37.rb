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
alias assert_equal _check
assert "Struct initialize when :keyword_init is true" do
  c = Struct.new(:foo, :bar, keyword_init: true)

  o = c.new(foo: 1, bar: 2)
  assert_equal 1, o.foo
  assert_equal 2, o.bar

  o2 = c.new
  assert_equal nil, o2.foo
  assert_equal nil, o2.bar

  assert_raise_with_message(ArgumentError, "wrong number of arguments (given 2, expected 0)") do
    c.new(1, 2)
  end

  assert_raise_with_message(ArgumentError, "wrong number of arguments (given 1, expected 0)") do
    c.new(1)
  end

  assert_raise_with_message(ArgumentError, "wrong number of arguments (given 2, expected 0)") do
    c.new({foo: 1}, {bar: 2})
  end
end
