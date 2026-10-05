def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert 'eval syntax error' do
  assert_raise(SyntaxError) do
    eval 'p "test'
  end
end
