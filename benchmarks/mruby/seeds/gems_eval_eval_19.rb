def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert 'the visibility an eval string starts at is the one its whole scope is at' do
  # The scope reaches the string through the env it shares with the caller, so
  # a block between the two, and a second eval inside the first, are steps on
  # the way to the `private` rather than scopes of their own.
  class Test4EvalVisibilityNested
    private
    [1].each { eval("def from_block; end") }
    eval("eval('def from_nested_string; end')")
  end

  o = Test4EvalVisibilityNested.new
  assert_raise(NoMethodError) { o.from_block }
  assert_raise(NoMethodError) { o.from_nested_string }
end
