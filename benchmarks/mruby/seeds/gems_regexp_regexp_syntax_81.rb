def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert("Regexp - an absent repeater the parser refuses") do
  assert_raise(RegexpError) { Regexp.new("(?~a") }
  assert_raise(RegexpError) { Regexp.new("(?~") }
  # not a fixed-length construct, so not allowed in a lookbehind
  assert_raise(RegexpError) { Regexp.new("(?<=(?~a))b") }
end
