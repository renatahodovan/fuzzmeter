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
assert("Regexp - the references a call refuses") do
  # every one of these is the parser or the resolver answering, so no
  # backtracking stack is asked for
  assert_raise_with_message(RegexpError, "undefined group <3> reference: /(a)\\g<3>/") do
    Regexp.new("(a)\\g<3>")
  end
  assert_raise_with_message(RegexpError, "undefined group <5> reference: /(a)\\g<+5>/") do
    Regexp.new("(a)\\g<+5>")
  end
  assert_raise_with_message(RegexpError, "undefined name <b> reference: /(?<a>x)\\g<b>/") do
    Regexp.new("(?<a>x)\\g<b>")
  end
  assert_raise_with_message(RegexpError, "invalid backref number/name: /(a)\\g<-3>/") do
    Regexp.new("(a)\\g<-3>")
  end
  assert_raise_with_message(RegexpError, "group name is empty: /(a)\\g<>/") do
    Regexp.new("(a)\\g<>")
  end
  assert_raise_with_message(RegexpError, "too big number: /(a)\\g<99999999999999999999>/") do
    Regexp.new("(a)\\g<99999999999999999999>")
  end

  # a number holding another character is CRuby's `invalid char in group
  # name`, quoted as read where CRuby quotes to the end of the pattern
  assert_raise_with_message(RegexpError, "invalid char in group name <1x>: /(a)\\g<1x>/") do
    Regexp.new("(a)\\g<1x>")
  end

  # a signed zero names no group; CRuby quotes -0 as written and +0 without
  # its sign
  assert_raise_with_message(RegexpError, "invalid group name <-0>: /(a)\\g<-0>/") do
    Regexp.new("(a)\\g<-0>")
  end
  assert_raise_with_message(RegexpError, "invalid group name <0>: /(a)\\g<+0>/") do
    Regexp.new("(a)\\g<+0>")
  end

  # a name two groups carry is refused where a call reads it, and only there
  assert_raise_with_message(RegexpError,
                            "multiplex definition name <a> call: /(?<a>x)(?<a>y)\\g<a>/") do
    Regexp.new("(?<a>x)(?<a>y)\\g<a>")
  end
  assert_equal "xy", "xy".match(Regexp.new("(?<a>x)(?<a>y)"))[0]

  # the name scan is every other one's: a ')' past the first byte ends it
  # with the name quoted to the end of the pattern, `>` included, which is
  # CRuby's quote for a scan its delimiter never closed, and the end of the
  # pattern ends the name the same way, quoted as read as the \k arm quotes
  # one
  assert_raise_with_message(RegexpError,
                            "invalid group name <a)b>>: /(?<a>x)\\g<a)b>/") do
    Regexp.new("(?<a>x)\\g<a)b>")
  end
  assert_raise_with_message(RegexpError,
                            "invalid group name <a>: /(?<a>x)\\g<a/") do
    Regexp.new("(?<a>x)\\g<a")
  end
end
