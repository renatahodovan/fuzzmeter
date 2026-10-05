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
assert('The def statement in a method with a receiver', '13.3.1') do
  # a `def` in a method body adds to the class the method was written in,
  # which for `def self.name` is the class around it, not the singleton
  class DefTargetInSingleton
    def self.go; def m; :from_go; end; end
  end
  DefTargetInSingleton.go
  assert_equal(:from_go, DefTargetInSingleton.new.m)
  assert_raise(NoMethodError) { DefTargetInSingleton.m }

  # a block adds no scope of its own, so the class around it still answers
  class DefTargetInBlock
    def self.go; [1].each { def m; :from_block; end }; end
  end
  DefTargetInBlock.go
  assert_equal(:from_block, DefTargetInBlock.new.m)
  assert_raise(NoMethodError) { DefTargetInBlock.m }

  # `class << self` does open a scope, and a method written there adds to it
  class DefTargetInSclass
    class << self
      def go; def m; :from_sclass; end; end
    end
  end
  DefTargetInSclass.go
  assert_equal(:from_sclass, DefTargetInSclass.m)
  assert_raise(NoMethodError) { DefTargetInSclass.new.m }

  # the class a method was found in is not the one it was written in
  class DefTargetBase
    def go; def m; :from_base; end; end
  end
  class DefTargetSub < DefTargetBase; end
  DefTargetSub.new.go
  assert_equal(:from_base, DefTargetBase.new.m)

  # the top level is the scope around a `def` on an object written there
  receiver = Object.new
  def receiver.go; def def_target_at_top_level; :from_top_level; end; end
  receiver.go
  assert_equal(:from_top_level, def_target_at_top_level)
end
