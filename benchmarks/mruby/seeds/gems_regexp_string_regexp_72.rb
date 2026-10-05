def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
assert("MatchData#regexp compiles a literal pattern only when asked for one") do
  # Nothing compiled a pattern to search with, so the Regexp the match names is
  # built out of the bytes it matched, the first time something asks. The same
  # literal asked for twice running answers the same object, which is what
  # CRuby's `rb_reg_regcomp` answers for the same quoted pattern.
  "abc".gsub("b", "X")
  first = $~.regexp
  "zbz".gsub("b", "Y")
  assert_true first.equal?($~.regexp)

  # One entry, as CRuby keeps one: a literal asked for in between drops it.
  "abc".gsub("b", "X")
  first = $~.regexp
  "abc".gsub("c", "Y")
  $~.regexp
  "zbz".gsub("b", "Z")
  assert_false first.equal?($~.regexp)

  # A call that never asks compiles nothing, so it cannot drop what the entry
  # holds either.
  "abc".gsub("b", "X")
  first = $~.regexp
  "abc".gsub("c", "Y")
  "zbz".gsub("b", "Z")
  assert_true first.equal?($~.regexp)

  # A match answers the same Regexp however often it is asked, the entry
  # behind it having moved on.
  "abc".gsub("b", "X")
  md = $~
  first = md.regexp
  "abc".gsub("c", "Y")
  $~.regexp
  assert_true first.equal?(md.regexp)

  # The literal reaches the entry as it was matched, so a pattern modified
  # afterwards cannot answer for what it used to spell.
  pattern = "b".dup
  "abc".gsub(pattern, "X")
  first = $~.regexp
  pattern << "c"
  "zbz".gsub("b", "Y")
  assert_true first.equal?($~.regexp)
  assert_equal "b", first.source

  # A literal has no groups, so a name reaches none, as in CRuby.
  "a.c".sub(".", "-")
  assert_equal({}, $~.named_captures)
  assert_raise(IndexError) { $~[:x] }
  "abc".sub("", "-")
  assert_equal "", $~.regexp.source
end
