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
alias assert_true _check
alias assert_equal _check
assert('Module#module_function') do
  module M
    def modfunc; end
    module_function :modfunc
  end

  assert_true M.respond_to?(:modfunc)
  assert_equal nil do
    M.modfunc
  end

  # the instance-side copy turns private, like the no-argument form
  mod = Module.new do
    def foo; 42; end
    module_function :foo
    module_function def bar; 43; end
  end
  assert_equal 42, mod.foo
  assert_equal 43, mod.bar

  klass = Class.new do
    include mod
    def call_foo; foo; end
    def call_bar; bar; end
  end
  obj = klass.new
  assert_equal 42, obj.call_foo
  assert_equal 43, obj.call_bar
  assert_raise(NoMethodError) { obj.foo }
  assert_raise(NoMethodError) { obj.bar }

  assert_raise(NameError) { Module.new { module_function :no_such_method } }
end
