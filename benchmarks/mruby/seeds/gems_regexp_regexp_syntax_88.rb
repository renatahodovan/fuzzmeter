def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias pass _check
assert("Regexp - the comment pass, the named-group scan and the parser skip the same constructs") do
  # Three readers step over the pattern's escapes, character classes and
  # POSIX brackets: the comment pass, which runs when the pattern holds a
  # `#`; the named-group pre-scan; and the parser, which under /x skips
  # whitespace between tokens and none inside those constructs. Every row
  # below is read by the pre-scan and the parser, and the rows with a `#`
  # by the pass as well. A rule lost from the pass takes a `#` inside a
  # class for a comment and eats the rest of the pattern; the same rule
  # lost from the pre-scan turns a bracketed "(?<" into a phantom named
  # group, which demotes the plain (b) that follows and shortens the match;
  # lost from the parser it strips a space that is a member. Either way the
  # row fails.
  x = Regexp::EXTENDED

  # an escape pair hides the '(' from the pre-scan and the parser
  assert_equal ["(<a>b", "b"],
               Regexp.new('\(?<a> (b)', x).match("(<a>b").to_a

  # a character class hides "(?<" and keeps its own spaces and its `#`
  assert_equal ["(?< #b", "b"],
               Regexp.new('[(?< a>#]+ (b)', x).match("(?< #b").to_a

  # a ']' written first is a member, so the class runs past it; no `#` in
  # these two, since CRuby's own pre-pass does not know this rule and takes
  # a `#` after `[]` for a comment, so it cannot settle what the pass makes
  # of one
  assert_equal ["] (?<b", "b"],
               Regexp.new('[] (?<a>]+(b)', x).match("] (?<b").to_a
  assert_equal ["zzb", "b"],
               Regexp.new('[^] (?<a>]+(b)', x).match("zzb").to_a

  # a POSIX bracket's ']' does not close the class either
  assert_equal ["a #(?<b", "b"],
               Regexp.new('[[:alpha:] #(?<a>]+(b)', x).match("a #(?<b").to_a

  # a `\u{...}` list is one escape, so its separating space survives /x and
  # its bytes are not read as pattern syntax
  assert_equal ["ab"], Regexp.new('\u{61 62}', x).match("ab").to_a
  assert_equal ["abcd", "c", "d"],
               Regexp.new('\u{61 62}(c)(d)', x).match("abcd").to_a
  assert_equal ["abcd", "c"],
               Regexp.new('\u{61 62}(?<n>c)(d)', x).match("abcd").to_a
  assert_equal ["abcd", "c", "d"],
               Regexp.new('[\u{61 62}]+(c)(d)', x).match("abcd").to_a

  # With no `#` the pass does not run, and with no whitespace /x gives the
  # parser nothing to skip, so both compiles read the same bytes and must
  # agree: /x by itself changes nothing about where a class or an escape
  # ends.
  [
    ['\(?<a>(b)',            "(<a>b"],
    ['[(?<a>]+(b)',          "(?<b"],
    ['[](?<a>]+(b)',         "](?<b"],
    ['[^](?<a>]+(b)',        "zzb"],
    ['[[:alpha:](?<a>]+(b)', "a(?<b"],
    ['[\]](?<a>x)(y)',       "]xy"],
    ['\\\\(?<a>x)(y)',       "\\xy"],
    ['\u{61}(?<n>b)(c)',     "abc"],
    ['[\u{61}]+(?<n>b)(c)',  "abc"],
    ['(a)(?<b>b)',           "ab"],
    ["\\(?'a'(b)",           "('a'b"],
    ["[(?'a]+(b)",           "(?'b"],
  ].each do |pat, subject|
    assert_equal Regexp.new(pat).match(subject).to_a,
                 Regexp.new(pat, x).match(subject).to_a
  end

  # A `\u{...}` list is not a place a named group can be declared, so the
  # scan must not read "(?<" out of one. The list here is malformed either
  # way and the pattern is rejected either way, but which error comes first
  # depends on the scan: taking the "(?<" for a declaration turns on the
  # demotion that rejects the leading \1 before the parser ever reaches the
  # bad list. CRuby reports the list, and so does the scan that treats
  # `\u{...}` as one escape.
  assert_raise_with_message(RegexpError,
                            "invalid Unicode list: /\\1\\u{(?<a>/") do
    Regexp.new("\\1\\u{(?<a>")
  end
end
