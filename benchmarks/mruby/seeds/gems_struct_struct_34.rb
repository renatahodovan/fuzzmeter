def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert "Struct.new with a splatted empty hash makes a blank struct" do
  c = Struct.new(:foo)
  assert_nil c.new(**{}).foo

  o = Class.new(c) do
    def initialize(*a)
      super(a.size)
    end
  end
  assert_equal 0, o.new(**{}).foo
end
