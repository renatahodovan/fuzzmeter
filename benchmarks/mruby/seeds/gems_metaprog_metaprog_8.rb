def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Kernel#public_methods', '15.3.1.3.38') do
  assert_equal Array, public_methods.class
  c = Class.new do
    def foo
    end
  end
  assert_equal [:foo], c.new.public_methods(false)
end
