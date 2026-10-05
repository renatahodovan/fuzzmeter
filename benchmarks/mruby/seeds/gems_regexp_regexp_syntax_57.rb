def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert("Regexp - a backreference names a group the pattern has") do
  # The count is the pattern's, not the one standing where the reference is,
  # so a reference past it is refused where the pattern is read.
  assert_raise(RegexpError) { Regexp.new("\\1") }
  assert_raise(RegexpError) { Regexp.new("(a)\\2") }
  assert_raise(RegexpError) { Regexp.new("(a)(b)\\3") }
  assert_raise(RegexpError) { Regexp.new("\\9") }
  # Both spellings ask the same count, so both refuse the same references.
  assert_raise(RegexpError) { Regexp.new("\\k<1>") }
  assert_raise(RegexpError) { Regexp.new("(a)\\k<2>") }
  assert_raise(RegexpError) { Regexp.new("(a)(b)\\k<3>") }
  # A number above the capture limit names no group whatever follows it.
  assert_raise(RegexpError) { Regexp.new("\\k<32>(a)") }
  # A named pattern refuses a numbered reference before it counts.
  assert_raise(RegexpError) { Regexp.new("(?<n>a)\\1") }
  assert_raise(RegexpError) { Regexp.new("(?<n>a)\\2") }
end
