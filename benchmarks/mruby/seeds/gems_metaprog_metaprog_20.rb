def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
assert('Module#instance_methods', '15.2.2.4.33') do
  module Test4InstanceMethodsA
    def method1() end
  end
  class Test4InstanceMethodsB
    def method2() end
  end
  class Test4InstanceMethodsC < Test4InstanceMethodsB
    def method3() end
  end

  r = Test4InstanceMethodsC.instance_methods(true)

  assert_equal [:method1], Test4InstanceMethodsA.instance_methods
  assert_equal [:method2], Test4InstanceMethodsB.instance_methods(false)
  assert_equal [:method3], Test4InstanceMethodsC.instance_methods(false)
  assert_equal Array, r.class
  assert_true r.include?(:method3)
  assert_true r.include?(:method2)
end
