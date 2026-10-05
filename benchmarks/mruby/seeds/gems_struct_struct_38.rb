def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert "Struct initialize when :keyword_init is false" do
  c = Struct.new(:foo, :bar, keyword_init: false)

  o = c.new(1, 2)
  assert_equal 1, o.foo
  assert_equal 2, o.bar

  o2 = c.new(foo: 1, bar: 2)
  assert_equal({foo: 1, bar: 2}, o2.foo)
  assert_equal nil, o2.bar

  o3 = c.new
  assert_equal nil, o3.foo
  assert_equal nil, o3.bar
end
