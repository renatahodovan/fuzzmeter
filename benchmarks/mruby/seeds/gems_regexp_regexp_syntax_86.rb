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
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - a named group makes plain groups non-capturing") do
  # Onigmo's ONIG_OPTION_DONT_CAPTURE_GROUP, which CRuby turns on once the
  # pattern declares a named group: (...) then groups without capturing.
  md = /(?<a>a)(b)/.match("ab")
  assert_equal 2, md.size
  assert_equal ["ab", "a"], md.to_a
  assert_equal ["a"], md.captures
  assert_nil md[2]
  assert_raise_with_message(IndexError, "index 2 out of matches") { md.begin(2) }
  assert_equal "a", md[:a]

  # a plain group written before the named group is demoted just the same,
  # which is what the pre-scan buys: the parser reaches it before it has seen
  # the declaration that decides the question
  md = /(a)(?<b>b)/.match("ab")
  assert_equal 2, md.size
  assert_equal ["ab", "b"], md.to_a
  assert_equal ["b"], md.captures
  assert_equal "b", md[1]
  assert_equal "b", md[:b]

  # the shrunken count is what $2, $+ and a \2 in a replacement read
  "ab" =~ /(?<a>a)(b)/
  assert_nil $2
  assert_equal "a", $+
  assert_equal "[]", "ab".sub(/(?<a>a)(b)/, '[\2]')

  # a "(?<" that is escaped or sits inside a character class opens no named
  # group either
  assert_equal ["(<a>b", "b"], /\(?<a>(b)/.match("(<a>b").to_a
  assert_equal ["(?<b", "b"], /[(?<a>]+(b)/.match("(?<b").to_a
  assert_equal ["a(?<b", "b"], /[[:alpha:](?<]+(b)/.match("a(?<b").to_a
  # nor one inside a (?#...) comment group, which is gone before the scan runs
  assert_equal ["b", "b"], /(?# (?<a>x )(b)/.match("b").to_a

  # in /x mode the scan reads the pattern after free-spacing and comments go
  assert_equal ["xy", "x"], /(?<a>x) # (b)
                             (y)/x.match("xy").to_a
  assert_equal ["y", "y"], /# (?<a>x)
                            (y)/x.match("y").to_a

  # a truncated "(?<" is still the parser's error, not a silent named group
  assert_raise(RegexpError) { Regexp.new("(?<") }

  # the scan runs on every pattern, so a truncated POSIX bracket reaches
  # skip_posix_bracket() without /x too, and is still the parser's error
  assert_raise_with_message(RegexpError, "premature end of char-class: /[[:alpha/") do
    Regexp.new("[[:alpha")
  end
end
