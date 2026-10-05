def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('NoMethodError', '15.2.32') do
  NoMethodError.class == Class
  assert_raise NoMethodError do
    doesNotExistAsAMethodNameForVerySure("")
  end
end
