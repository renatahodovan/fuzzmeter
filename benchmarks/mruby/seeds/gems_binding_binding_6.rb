def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert "Kernel#binding and .eval from C" do
  assert_raise(RuntimeError) { binding_in_c }
end
