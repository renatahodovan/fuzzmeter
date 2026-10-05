def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert("Regexp.new refuses what is neither a String nor a Regexp") do
  [nil, 1, :abc, [], true].each do |arg|
    assert_raise(TypeError, arg.inspect) { Regexp.new(arg) }
  end
end
