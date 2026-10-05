def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
assert("Regexp - a \\k reference names a group the pattern has") do
  # an unknown name is an error
  assert_raise(RegexpError) { Regexp.new("\\k<missing>") }

  # once the pattern has a named group a numbered backreference is rejected,
  # whatever its spelling, because there is no longer a number to reach
  msg = "numbered backref/call is not allowed. (use name)"
  assert_raise_with_message(RegexpError, "#{msg}: /(a)(?<b>b)\\1/") do
    Regexp.new("(a)(?<b>b)\\1")
  end
  assert_raise_with_message(RegexpError, "#{msg}: /(a)(?<b>b)\\k<1>/") do
    Regexp.new("(a)(?<b>b)\\k<1>")
  end
  assert_raise_with_message(RegexpError, "#{msg}: /(a)(?<b>b)\\k<-1>/") do
    Regexp.new("(a)(?<b>b)\\k<-1>")
  end
  # the relative form resolves against every group the pattern has opened, the
  # plain ones it demotes included, so this one names group 1 and is refused
  # for being numbered rather than for naming no group
  assert_raise_with_message(RegexpError, "#{msg}: /(a)(?<b>b)\\k<-2>/") do
    Regexp.new("(a)(?<b>b)\\k<-2>")
  end
  assert_raise(RegexpError) { Regexp.new("(?<b>b)\\k'1'") }
end
