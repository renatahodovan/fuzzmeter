def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert("String#% invalid format") do
  assert_raise ArgumentError do
    "%?" % ""
  end
end
