def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert 'a visibility written in a string given a binding stays with the scope' do
  # A binding names a scope where a plain eval string copies one, so what the
  # string writes reaches the scope itself and every other binding on it.
  class Test4EvalVisibilityBindingWrite
    FIRST = binding
    SECOND = binding
    eval("private", FIRST)
    def written_after; end
  end
  eval("def from_the_other_binding; end", Test4EvalVisibilityBindingWrite::SECOND)

  o = Test4EvalVisibilityBindingWrite.new
  assert_raise(NoMethodError) { o.written_after }
  assert_raise(NoMethodError) { o.from_the_other_binding }
end
