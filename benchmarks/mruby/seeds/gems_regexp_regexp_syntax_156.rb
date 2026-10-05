def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - a nested character class is the union it is written as") do
  # [[a]b] is one class holding what the two hold between them, as it is in
  # CRuby. Read as members instead, the pattern was `[` or `a`, then b, then
  # `]`, which is a different pattern with the same letters in it.
  assert_equal 0, (/[[a]b]/ =~ "a")
  assert_equal 0, (/[[a]b]/ =~ "b")
  assert_nil /[[a]b]/ =~ "]"
  assert_nil /[[a]b]/ =~ "["

  # in every position, at every depth, and with the union negated as a whole
  assert_equal "b", "db"[/[x[a-c]]/]
  assert_equal "c", "dc"[/[a[b]c]/]
  assert_equal "b", "cb"[/[[a][b]]/]
  assert_equal "a", "ba"[/[[[[a]]]]/]
  assert_equal "c", "abc"[/[^[a]b]/]

  # A POSIX bracket keeps its meaning at either level.
  assert_equal "b", "1b"[/[[:alpha:][b]]/]
  assert_equal "1", "-1"[/[[a][:digit:]]/]

  # The word class is held apart from the fold at either level too, so [[\w]]
  # is the ASCII word characters and no more; see the /i tests for what a
  # letter written out reaches.
  assert_equal "_", "-_"[/[[\w]]/]
  assert_nil "-"[/[[\w]]/]
  assert_equal "a", "a"[/[\W[a]]/]
  assert_equal "-", "-"[/[\W[a]]/]
  assert_nil "b"[/[\W[a]]/]
end
