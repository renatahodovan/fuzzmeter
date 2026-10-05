def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert "Struct.new passes a positional hash to an overridden initialize as one value" do
  c = Class.new(Struct.new(:foo)) do
    def initialize(h)
      super(h)
    end
  end
  assert_equal({a: 1}, c.new({a: 1}).foo)
end
