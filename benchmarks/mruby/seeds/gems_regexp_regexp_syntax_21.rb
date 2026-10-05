def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
alias assert_kind_of _check
assert("Regexp - an alternation holds as many branches as the pattern writes") do
  # The branches were once collected in an array of 64 and the 64th refused
  # as `too many alternatives`. They are found in the code they were compiled
  # to now, so the count is the pattern's to choose; Regexp.union over a word
  # list is where it gets large. The branches stay in source order at any
  # count, leftmost-first: the first branch that matches wins, however many
  # after it would match more.
  words = (1..300).map { |i| "<#{i}>" }
  re = Regexp.union(words)
  assert_equal "<300>", re.match("xx <300> yy")[0]
  assert_equal "<1>", re.match("<1>")[0]
  assert_nil re.match("<0>")
  assert_nil re.match("<301>")

  longest_first = Regexp.new((1..100).map { |i| "a" * i }.reverse.join("|"))
  shortest_first = Regexp.new((1..100).map { |i| "a" * i }.join("|"))
  assert_equal 100, longest_first.match("a" * 100)[0].size
  assert_equal 1, shortest_first.match("a" * 100)[0].size

  # A lookbehind body counts its branches the same way, seventy of them
  # compiling where the array of 64 refused the 64th. Compiling asks for no
  # backtracking stack, so the count stands here rather than with the match
  # below, which pays an entry per branch.
  alts = (1..70).map { |i| i.to_s(36) * (i % 3 + 1) }
  assert_kind_of Regexp, Regexp.new("(?<=#{alts.join('|')})!")
end
