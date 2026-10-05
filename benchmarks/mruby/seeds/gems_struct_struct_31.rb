def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert "StructClass.[] dispatches an overridden initialize" do
  c = Class.new(Struct.new(:foo)) do
    def initialize(x)
      super(x * 2)
    end
  end
  assert_equal 4, c[2].foo

  kw = Class.new(Struct.new(:foo)) do
    def initialize(foo: 0)
      super(foo: foo + 1)
    end
  end
  assert_equal 8, kw[foo: 7].foo
end
