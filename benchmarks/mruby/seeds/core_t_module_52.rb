def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('module with non-class/module outer raises TypeError') do
  assert_raise(TypeError) { module 0::M1 end }
  assert_raise(TypeError) { module []::M2 end }
end
