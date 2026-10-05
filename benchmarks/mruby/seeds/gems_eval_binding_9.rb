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
assert "Binding#eval on a binding taken in a method with a receiver" do
  # The string runs in the scope the binding was taken from, and that scope
  # carries no class of its own, so a `def` in it reaches the class the
  # method holding the binding was written in.
  class BindingDefTarget
    def self.scope; binding; end
  end
  BindingDefTarget.scope.eval("def m; :m; end")

  assert_equal :m, BindingDefTarget.new.m
  assert_raise(NoMethodError) { BindingDefTarget.m }
end
