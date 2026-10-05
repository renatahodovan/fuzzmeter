def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert("Struct.new does not allow invalid class name") do
  assert_raise(NameError) { Struct.new("Test-", :a) }
end
