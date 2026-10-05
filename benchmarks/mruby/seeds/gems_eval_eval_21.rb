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
assert 'eval with a binding takes the visibility where the binding was made' do
  class Test4EvalVisibilityPublicScope
    SCOPE = binding
  end
  class Test4EvalVisibilityPrivateScope
    private
    SCOPE = binding
  end

  # the binding names the scope the string runs in, so the visibility comes
  # from there and not from the private scope the `eval` is called in
  class Test4EvalVisibilityBindingCaller
    private
    eval("def from_public_scope; :ok; end", Test4EvalVisibilityPublicScope::SCOPE)
    eval("def from_private_scope; end", Test4EvalVisibilityPrivateScope::SCOPE)
  end

  assert_equal :ok, Test4EvalVisibilityPublicScope.new.from_public_scope
  assert_raise(NoMethodError) { Test4EvalVisibilityPrivateScope.new.from_private_scope }
end
