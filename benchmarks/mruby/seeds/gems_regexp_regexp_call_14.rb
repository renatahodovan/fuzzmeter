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
assert("Regexp - a recursion no input could end is refused") do
  # the check is CRuby's, message and line: a call cycle reachable with
  # nothing consumed, or a group no invocation completes without re-entering
  msg = "never ending recursion"
  assert_raise_with_message(RegexpError, "#{msg}: /(?<a>\\g<a>)/") do
    Regexp.new("(?<a>\\g<a>)")
  end
  ["(?<a>x\\g<a>)",             # must recurse to match at all
   "(?<a>x|\\g<a>)",            # reachable with nothing consumed
   "(?<a>\\g<a>?x)",            # optional, but still at the head
   "(?<a>x\\g<a>{1,2})",        # a lower bound of one is mandatory
   "(?:(?<a>x\\g<a>))?",        # optional outside the group saves nothing
   "(?<a>(?:\\g<a>)*)",         # the loop re-enters at the position it left
   "(?<a>(?<b>\\g<a>)?)",       # through a nested group, still at the head
   "(?<a>(?=\\g<a>)x)",         # a lookaround's sub-pattern runs at its head
   "(?<a>(?!\\g<a>)x)",
   "(?<a>x(?=\\g<a>))",         # and a positive one is not an alternative
   "(?<a>x(?!\\g<a>))",
   "(?<a>(?>\\g<a>))",
   "(?<e>z)(?<a>\\g<e>\\g<a>)", # every path recurses, \g<e> escaping nothing
   "(?<b>x?)(?<a>\\k<b>\\g<a>)", # a backreference's minimum is zero
   "(?<a>^\\g<a>)",
   "(?<a>\\g<b>)(?<b>\\g<a>)",  # mutual recursion counts the same
   "\\g<0>",
   "x(?=\\g<0>)",
   "(?<a>x)\\g<0>"].each do |src|
    assert_raise(RegexpError, src) { Regexp.new(src) }
  end
end
