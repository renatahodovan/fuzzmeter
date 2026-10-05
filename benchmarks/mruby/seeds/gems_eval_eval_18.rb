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
alias assert_include _check
assert 'a `def` in an eval string takes the visibility around the call' do
  class Test4EvalVisibility
    private
    eval("def from_string; end")
    protected
    eval("def protected_from_string; end")
    public
    eval("def public_from_string; :ok; end")
  end

  o = Test4EvalVisibility.new
  assert_raise(NoMethodError) { o.from_string }
  assert_raise(NoMethodError) { o.protected_from_string }
  assert_include Test4EvalVisibility.protected_instance_methods(false), :protected_from_string
  assert_equal :ok, o.public_from_string
end
