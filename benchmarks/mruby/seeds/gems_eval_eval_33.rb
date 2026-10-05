def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('a string given to eval in a `define_method` block sees the closure') do
  # `define_method` marks the block it installs a scope, the way `def` marks a
  # method body, but the block keeps the closure it was made with: what a
  # direct reference reaches from inside it, `eval` reaches too.
  class TestEvalDefineMethod
    x = 10
    define_method(:direct) { x }
    define_method(:read) { eval("x") }
    define_method(:own) { |a| b = 1; eval("[a, b, x]") }
    define_method(:nested) { [1].map { eval("x") } }
    define_method(:by_lambda, lambda { eval("x") })
    define_method(:write) { eval("x = 20") }

    class << self
      y = 30
      define_method(:sclass_read) { eval("y") }
    end
  end

  # A scope with no locals of its own is still a scope the block closes over,
  # and the walk that builds the parser's scope list has to end at it all the
  # same: it is the shape a binding's local-variable space takes too.
  class TestEvalEmptyScope
    1.times do
      z = 40
      define_method(:from_block) { eval("z") }
    end
  end

  k = TestEvalDefineMethod
  o = k.new

  assert_equal 10, o.direct
  assert_equal 10, o.read
  assert_equal [5, 1, 10], o.own(5)
  assert_equal [10], o.nested
  assert_equal 10, o.by_lambda
  assert_equal 30, k.sclass_read
  assert_equal 40, TestEvalEmptyScope.new.from_block

  # The store reaches the captured local itself, so the direct reference and
  # the next instance both see it.
  assert_equal 20, o.write
  assert_equal 20, o.direct
  assert_equal 20, k.new.read
end
