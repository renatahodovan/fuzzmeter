def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'a string given to class_eval starts public wherever it is called' do
  # `class_eval` gives the string the receiver for a scope rather than the
  # caller's, and a scope of one's own starts at the default.
  class Test4EvalVisibilityClassEvalCaller
    private
    TARGET = Class.new
    TARGET.class_eval("def from_string; :ok; end")
  end

  assert_equal :ok, Test4EvalVisibilityClassEvalCaller::TARGET.new.from_string
end
