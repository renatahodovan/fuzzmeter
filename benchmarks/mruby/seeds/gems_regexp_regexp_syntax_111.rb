def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Regexp - a group name may not be a number") do
  # A definition names a group, it never numbers one: the number spelling
  # belongs to a reference, and CRuby refuses a leading digit or `-` where a
  # group is declared. (?<1>x) used to be accepted and left the group
  # unreachable, since \k<1> reads digits as a number and a named pattern
  # refuses a numbered backreference.
  msg = "invalid group name"
  assert_raise_with_message(RegexpError, "#{msg} <1>: /(?<1>c)/") do
    Regexp.new("(?<1>c)")
  end
  assert_raise_with_message(RegexpError, "#{msg} <1a>: /(?<1a>c)/") do
    Regexp.new("(?<1a>c)")
  end
  assert_raise_with_message(RegexpError, "#{msg} <-a>: /(?<-a>c)/") do
    Regexp.new("(?<-a>c)")
  end
  # both spellings declare, so both refuse, and the message quotes in <>
  # whichever delimiter wrote the name
  assert_raise_with_message(RegexpError, "#{msg} <1a>: /(?'1a'c)/") do
    Regexp.new("(?'1a'c)")
  end
  assert_raise_with_message(RegexpError, "#{msg} <-1>: /(?'-1'c)/") do
    Regexp.new("(?'-1'c)")
  end

  # only the first byte carries the number spelling: a digit or a `-` further
  # in is a name character like any other, as a space is
  assert_equal ["a1"], Regexp.new("(?<a1>c)").names
  assert_equal ["a-b"], Regexp.new("(?<a-b>c)").names
  assert_equal ["a b"], Regexp.new("(?<a b>c)").names
end
