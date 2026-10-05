def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert "Binding#eval with Binding.new via UnboundMethod" do
  assert_raise(NoMethodError) { Class.instance_method(:new).bind_call(Binding) }
end
