def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('class with non-class/module outer raises TypeError') do
  assert_raise(TypeError) { class 0::C1; end }
  assert_raise(TypeError) { class []::C2; end }
end
