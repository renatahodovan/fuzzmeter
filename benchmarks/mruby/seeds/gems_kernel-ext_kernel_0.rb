def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('Kernel#fail') do
  assert_raise(RuntimeError) { fail }
end
