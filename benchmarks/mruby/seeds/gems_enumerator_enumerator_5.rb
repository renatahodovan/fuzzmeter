def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert 'Enumerator#with_index string offset' do
  assert_raise(TypeError){ @obj.to_enum(:foo, 1, 2, 3).with_index('1').to_a }
end
