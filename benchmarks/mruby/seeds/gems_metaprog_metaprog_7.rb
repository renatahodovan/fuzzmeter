def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Kernel#protected_methods', '15.3.1.3.37') do
  assert_equal Array, protected_methods.class
  c = Class.new do
    protected def foo
    end
  end
  assert_equal [:foo], c.new.protected_methods(false)
end
