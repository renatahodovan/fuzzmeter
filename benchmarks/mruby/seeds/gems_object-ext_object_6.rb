def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
module InstanceExecGivenMethodMaker
  # Run in a method, for the same reason as above.
  def self.on(o); o.instance_exec { def direct; def from_direct; end; end; def in_block; [1].each { def from_block; end }; end }; end
end
assert('a `def` in a method written in a block given to instance_exec adds to the receiver') do
  # The method carries the singleton class the block was given, not the
  # cref of the block, so a `def` in its body, or in a block made there,
  # adds to the receiver as the `def` written in the block does.
  o = Object.new
  InstanceExecGivenMethodMaker.on(o)
  o.direct
  o.in_block
  assert_true o.respond_to?(:from_direct)
  assert_true o.respond_to?(:from_block)
  assert_false Object.new.respond_to?(:from_direct, true)
  assert_false Object.new.respond_to?(:from_block, true)
end
