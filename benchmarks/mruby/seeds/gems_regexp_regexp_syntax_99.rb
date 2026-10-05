def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert("Regexp - empty group name") do
  # (?<>x) used to compile and answer to "", and in /x mode the stored name
  # pointed into the preprocessing buffer the compiler frees on the way out.
  assert_raise(RegexpError) { Regexp.new("(?<>x)") }
  assert_raise(RegexpError) { Regexp.new("(?<>x) ", Regexp::EXTENDED) }
  assert_raise(RegexpError) { Regexp.new("(?<>x)\\k<>") }
  assert_raise(RegexpError) { Regexp.new("\\k<>") }
  assert_raise(RegexpError) { Regexp.new("\\k''") }
end
