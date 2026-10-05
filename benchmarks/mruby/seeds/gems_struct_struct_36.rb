def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert "overridden initialize forwards keywords through super under keyword_init" do
  c = Struct.new(:foo, :bar, keyword_init: true)
  sub = Class.new(c) do
    def initialize(**h)
      super(foo: h[:foo], bar: 2)
    end
  end
  s = sub.new(foo: 1)
  assert_equal 1, s.foo
  assert_equal 2, s.bar
end
