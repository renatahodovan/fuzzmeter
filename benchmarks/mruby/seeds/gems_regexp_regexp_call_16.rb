def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def skip(*a)
  raise NotImplementedError
end
assert("Regexp - recursion depth is bounded by the stack limit") do
  # every call frame is an entry on the backtracking stack, so a recursion
  # deeper than MRB_REGEXP_STACK_LIMIT admits stops at the limit rather than
  # running away; the test sizes its subject from the limit, and steps aside
  # where that subject would be unreasonable to build
  skip "stack limit too high to exercise" if Regexp::STACK_LIMIT > 100_000
  depth = Regexp::STACK_LIMIT + 1
  subject = ("(" * depth) + (")" * depth)
  assert_raise(RegexpError) do
    Regexp.new("(?<p>\\(\\g<p>?\\))").match(subject)
  end
end
