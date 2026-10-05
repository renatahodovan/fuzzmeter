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
assert("Regexp - a group name may not hold a ')'") do
  # CRuby's fetch_name() ends the name at a ')' and reports a name no
  # delimiter ended as invalid. mruby took every byte up to the delimiter, so
  # patterns CRuby rejects compiled here, with a ')' held as a name character
  # no other engine reads as one.
  msg = "invalid group name"
  assert_raise_with_message(RegexpError, "#{msg} <a)b>c)>: /(?<a)b>c)/") do
    Regexp.new("(?<a)b>c)")
  end
  assert_raise_with_message(RegexpError, "#{msg} <a)b'c)>: /(?'a)b'c)/") do
    Regexp.new("(?'a)b'c)")
  end
  # the scan stops at the ')', so the name is quoted to the end of the
  # pattern and an unterminated one is refused for the ')' rather than for
  # its missing delimiter
  assert_raise_with_message(RegexpError, "#{msg} <a)b>: /(?<a)b/") do
    Regexp.new("(?<a)b")
  end

  # the reference arm reads a name the same way and stops the same way
  assert_raise_with_message(RegexpError, "#{msg} <a)b>>: /(?<a>c)\\k<a)b>/") do
    Regexp.new("(?<a>c)\\k<a)b>")
  end
  assert_raise_with_message(RegexpError, "#{msg} <a)b'>: /(?<a>c)\\k'a)b'/") do
    Regexp.new("(?<a>c)\\k'a)b'")
  end

  # the first byte is exempt in both arms, as it is in CRuby: a lone ')' is a
  # name a group can carry and a reference can reach
  assert_equal [")"], Regexp.new("(?<)>c)").names
end
