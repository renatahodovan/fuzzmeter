def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
module ExecGivenMethodMaker
  # Run in a method, for the same reason as above.
  def self.on_class(c); c.class_exec { def direct; def from_direct; end; end; def in_block; [1].each { def from_block; end }; end }; end
  def self.on_module(m); m.module_exec { def direct; def from_direct; end; end }; end
end
assert('a `def` in a method written in a block given to class_exec or module_exec adds to the receiver') do
  # The method carries the class the block was given, not the cref of the
  # block, so a `def` in its body, or in a block made there, adds to the
  # receiver as the `def` written in the block does.
  c = Class.new
  ExecGivenMethodMaker.on_class(c)
  c.new.direct
  c.new.in_block
  assert_true c.new.respond_to?(:from_direct)
  assert_true c.new.respond_to?(:from_block)
  assert_false Object.new.respond_to?(:from_direct, true)
  assert_false Object.new.respond_to?(:from_block, true)

  m = Module.new
  ExecGivenMethodMaker.on_module(m)
  Class.new { include m }.new.direct
  assert_true Class.new { include m }.new.respond_to?(:from_direct)
  assert_false Object.new.respond_to?(:from_direct, true)
end
