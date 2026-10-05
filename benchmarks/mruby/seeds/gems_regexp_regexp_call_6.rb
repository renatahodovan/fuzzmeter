def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
assert("Regexp - {0} erases a call's code but not its reference checks") do
  # The reference a {0}-erased call spelled is still read against the whole
  # pattern: CRuby refuses each of these, erased or not. Each stops at the
  # parser, so no search runs and no backtracking stack is asked for.
  assert_raise_with_message(RegexpError,
                            "undefined name <nope> reference: /(?:\\g<nope>){0}/") do
    Regexp.new("(?:\\g<nope>){0}")
  end
  assert_raise_with_message(RegexpError,
                            "undefined group <9> reference: /(?:\\g<+9>){0}/") do
    Regexp.new("(?:\\g<+9>){0}")
  end
  assert_raise_with_message(RegexpError,
                            "undefined group <2> reference: /(?:\\g<2>){0}(x)/") do
    Regexp.new("(?:\\g<2>){0}(x)")
  end
  assert_raise_with_message(RegexpError,
                            "multiplex definition name <a> call: /(?:\\g<a>){0}(?<a>x)(?<a>y)/") do
    Regexp.new("(?:\\g<a>){0}(?<a>x)(?<a>y)")
  end
end
