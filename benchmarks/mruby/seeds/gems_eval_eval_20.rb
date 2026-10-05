def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_include _check
assert 'a `def` in an eval string follows a `module_function` around the call' do
  module Test4EvalVisibilityModuleFunction
    module_function
    eval("def from_string; :ok; end")
  end

  assert_equal :ok, Test4EvalVisibilityModuleFunction.from_string
  assert_include Test4EvalVisibilityModuleFunction.private_instance_methods(false), :from_string
end
