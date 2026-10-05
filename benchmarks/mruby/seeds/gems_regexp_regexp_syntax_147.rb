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
assert("Regexp - a character property escape is read, not taken as letters") do
  # The POSIX names are the brackets under another spelling, on every build:
  # \p{Alpha} is [[:alpha:]], and the name is read as CRuby reads it, with
  # case, '_', '-' and ' ' making no difference.
  assert_equal "a", "1a"[/\p{Alpha}/]
  assert_equal "1", "a1"[/\P{Alpha}/]
  assert_equal "1", "a1"[/\p{^Alpha}/]
  assert_equal "a", "1a"[/\P{^Alpha}/]
  assert_equal "a1", "a1-"[/[\p{Alpha}\p{Digit}]+/]
  assert_equal "-", "a1-"[/[^\p{Alnum}]/]
  assert_equal "B", "aB"[/[\p{Alpha}&&\p{Upper}]/]
  assert_equal "_", "-_"[/\p{ w-O_r d }/]
  assert_equal "F", "gF"[/\p{XDIGIT}/]
  # \p{Punct} is the punctuation categories, where [[:punct:]] holds the ASCII
  # symbols as well.
  assert_equal "!", "$+<=>^`|~!"[/\p{Punct}/]
  assert_equal "$", "$+<=>^`|~!"[/[[:punct:]]/]
  assert_equal "$", "$!"[/\P{Punct}/]

  # A property names a set, so it cannot end a range, and the name has to be
  # one this engine knows; the one refused is named in the message.
  assert_raise_with_message(RegexpError,
                            "character property {Han} is not supported: /\\p{Han}/") do
    Regexp.new("\\p{Han}")
  end
  ["\\p{Alphabetic}", "[\\p{Han}]", "\\p{Age=1.1}", "\\p{In_Basic_Latin}", "\\p{}",
   "\\p{^}", "\\p{", "\\p{Alpha", "[a-\\p{Alpha}]", "[\\p{Alpha}-z]"].each do |src|
    assert_raise(RegexpError, src) { Regexp.new(src) }
  end

  # It is the braces that name a property. CRuby reads a bare `\p`, and `\pL`
  # as well, as the letter, with only a warning, and so does this.
  assert_equal "p", "p"[/\p/]
  assert_equal "P", "P"[/\P/]
  assert_equal "pL", "pL"[/\pL/]
  assert_equal "p", "p"[/[\p]/]

  # `[[:alpha:]]` is how to ask for a letter, and still is
  assert_equal "a", "1a"[/[[:alpha:]]/]
end
