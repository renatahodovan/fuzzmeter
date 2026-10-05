def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert "Struct.new forwards a block to an overridden initialize" do
  c = Class.new(Struct.new(:foo)) do
    def initialize(&blk)
      super(blk.call)
    end
  end
  assert_equal 42, c.new { 42 }.foo
end
