def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
assert("Regexp - numeric \\k backreference out of int range") do
  # The digit accumulator is an int with no bound, so 4294967297 used to wrap
  # to 1 and bind this backreference to group 1 instead of raising.
  msg = "too big number"
  assert_raise_with_message(RegexpError, "#{msg}: /(a)\\k<4294967297>/") do
    Regexp.new("(a)\\k<4294967297>")
  end
  assert_raise_with_message(RegexpError, "#{msg}: /(a)\\k<-4294967297>/") do
    Regexp.new("(a)\\k<-4294967297>")
  end
  assert_raise_with_message(RegexpError, "#{msg}: /(a)(b)\\k<4294967298>/") do
    Regexp.new("(a)(b)\\k<4294967298>")
  end
end
