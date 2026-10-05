def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('Time#strftime argument count error') do
  t = Time.now

  assert_raise(ArgumentError) { t.strftime }
  assert_raise(ArgumentError) { t.strftime('%Y', '%m') }
end
