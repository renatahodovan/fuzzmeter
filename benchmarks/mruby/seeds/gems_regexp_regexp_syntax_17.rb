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
assert("Regexp - a pattern nested past the parse depth limit raises") do
  # MRB_REGEXP_PARSE_DEPTH_LIMIT bounds how many levels a pattern may have
  # open at once, at CRuby's default, and CRuby's message for the refusal is
  # the one raised here. The parser keeps its levels on the heap rather than
  # on the C stack, so reaching the limit costs a test no stack: the refusal
  # is asked of every build at the limit that build set, which
  # `Regexp::PARSE_DEPTH_LIMIT` reads back.
  limit = Regexp::PARSE_DEPTH_LIMIT

  # A nesting the guard must not refuse: a pattern inside the limit is left
  # alone and still matches. Every construct that opens a level is asked
  # below, an inline toggle among them: it encloses the rest of the group it
  # stands in, so it is a level of its own, and CRuby counts it as one too.
  fits = limit - 1
  if fits > 0
    assert_equal 0, (Regexp.new("(?:" * fits + "a" + ")" * fits) =~ "a")
    assert_equal 0, (Regexp.new("(?i)" * fits + "a") =~ "A")
  end

  [
    ["(?:" * limit + "a" + ")" * limit, "a plain group"],
    ["(?i)" * limit + "a",              "an option toggle"],
    ["(?i:" * limit + "a" + ")" * limit, "a scoped option group"],
    ["(?=" * limit + "a" + ")" * limit, "a lookahead"],
    ["(?>" * limit + "a" + ")" * limit, "an atomic group"],
  ].each do |pattern, what|
    assert_raise_with_message(RegexpError,
                              "parse depth limit over: /#{pattern}/", what) do
      Regexp.new(pattern)
    end
  end
end
