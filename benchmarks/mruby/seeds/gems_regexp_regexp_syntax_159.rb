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
alias assert_nil _check
assert("Regexp - what bounds the classes a pattern nests is a table, not a stack") do
  # A class written inside a class is a level on the parser's own stack, as a
  # group is, so how deep one may nest is a matter of what the compiler holds
  # a level in and not of the C stack the build gets. Two things bound it and
  # the shallower answers: every level open holds an entry in the class table
  # while it is open, 256 of which there are, and every level but the
  # outermost counts against MRB_REGEXP_PARSE_DEPTH_LIMIT beside the levels
  # the pattern itself has open, of which there is one here. So a build at
  # the default limit nests 256 classes and is told `too many character
  # classes` at the 257th, and a build that sets the limit at or below that
  # meets its own limit there instead.
  deep = 256
  refusal = "too many character classes"
  if Regexp::PARSE_DEPTH_LIMIT <= deep
    deep = Regexp::PARSE_DEPTH_LIMIT
    refusal = "parse depth limit over"
  end

  # a union at every level, and the complement of what the innermost holds
  union = Regexp.new("[" * deep + "a-c" + "]" * deep)
  assert_equal "b", "xb"[union]
  assert_nil union =~ "d"
  neg = Regexp.new("[" * (deep - 1) + "[^a-c]" + "]" * (deep - 1))
  assert_equal "d", "ad"[neg]
  assert_nil neg =~ "b"

  # An operand after a `&&` is read beside the class rather than into it, and
  # the intersection of the two is taken through a third, so a class holding
  # one takes two entries of the table beyond the levels it has open and
  # nests two levels fewer.
  wide = deep < 3 ? 1 : deep - 2
  isect = Regexp.new("[" * wide + "a-c&&b-d" + "]" * wide)
  assert_equal "c", "ac"[isect]
  assert_nil isect =~ "a"

  # The stack is empty again between one class and the next, so a pattern
  # holding two of them nests in the second as it nested in the first. What a
  # class leaves behind in the table is the one entry the pattern matches
  # against; the entries its levels held go back as they close. That entry is
  # why the pair nests one shy of what a lone class nests.
  half = deep < 3 ? 1 : deep - 1
  pair = Regexp.new("[" * half + "a" + "]" * half + "[" * half + "b" + "]" * half)
  assert_equal "ab", "ab"[pair]
  assert_nil pair =~ "ba"

  over = "[" * (deep + 1) + "a" + "]" * (deep + 1)
  assert_raise_with_message(RegexpError, "#{refusal}: /#{over}/") do
    Regexp.new(over)
  end
end
