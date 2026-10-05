def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('Time#strftime argument type error') do
  t = Time.now

  assert_raise(TypeError) { t.strftime(123) }
  assert_raise(TypeError) { t.strftime(nil) }
end
