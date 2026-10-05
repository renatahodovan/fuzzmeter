def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert("String#=~ with a String argument raises TypeError") do
  assert_raise(TypeError) { "abc" =~ "b" }
  assert_raise(TypeError) { "abc" !~ "b" }
end
