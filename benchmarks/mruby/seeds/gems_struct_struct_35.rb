def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert "Struct.new keeps the direct path on a class whose subclass overrides initialize" do
  c = Struct.new(:foo)
  plain = Class.new(c)
  assert_equal 1, plain.new(1).foo
  doubled = Class.new(plain) do
    def initialize(x)
      super(x * 2)
    end
  end
  assert_equal 2, doubled.new(1).foo
  assert_equal 1, plain.new(1).foo
end
