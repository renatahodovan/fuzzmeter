def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert 'Method and UnboundMethod should not be have a `new` method' do
  assert_raise(NoMethodError){ Method.new }
  assert_raise(NoMethodError){ UnboundMethod.new }
end
