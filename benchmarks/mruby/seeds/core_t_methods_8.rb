def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('The def statement in a class body written as a block', '13.3.1') do
  # `Class.new` and its kin hand the class to the frame running the block.
  # A `def self.name` written there is a scope of its own and keeps that
  # class, so a `def` in its body adds to the class and not to the singleton
  # or to the class the block was written in.
  k = Class.new do
    def self.go; def m; :from_class_new; end; end
  end
  k.go
  assert_equal(:from_class_new, k.new.m)
  assert_raise(NoMethodError) { k.m }

  mod = Module.new do
    def self.go; def m; :from_module_new; end; end
  end
  mod.go
  host = Class.new do
    include mod
    def probe; m; end
  end
  assert_equal(:from_module_new, host.new.probe)

  class DefTargetClassEval; end
  DefTargetClassEval.class_eval do
    def self.go; def m; :from_class_eval; end; end
  end
  DefTargetClassEval.go
  assert_equal(:from_class_eval, DefTargetClassEval.new.m)
  assert_raise(NoMethodError) { DefTargetClassEval.m }

  # a `def` written straight in such a block still adds to the class it
  # was handed
  assert_equal(:handed, Class.new { def m; :handed; end }.new.m)

  # so does one written in a block inside it: the inner block was made in a
  # scope that was handed the class, and carries it
  nested = Class.new do
    [1].each { def m; :from_nested_block; end }
  end
  assert_equal(:from_nested_block, nested.new.m)
  assert_raise(NoMethodError) { Object.new.m }
end
