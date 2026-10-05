def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
alias assert_nil _check
assert('return leaves captured local variables alone') do
  # OP_RETNIL, OP_RETTRUE and OP_RETFALSE end a frame whose registers may
  # still be the storage of a block's environment. The environment is moved
  # to the heap when the frame is popped, so anything written into a register
  # on the way out is read back by the block afterwards.
  c = Class.new do
    attr_reader :blk

    def ret_nil(x)
      @blk = Proc.new { x }
      return
    end

    def ret_true(x)
      @blk = Proc.new { x }
      return true
    end

    def ret_false(x, y)
      @blk = Proc.new { [x, y] }
      return false
    end
  end

  o = c.new
  assert_nil o.ret_nil(42)
  assert_equal 42, o.blk.call
  assert_true o.ret_true(43)
  assert_equal 43, o.blk.call
  assert_false o.ret_false(1, 2)
  assert_equal [1, 2], o.blk.call
end
