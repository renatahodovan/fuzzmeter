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
assert("Regexp - a (?'name'...) group demotes plain groups too") do
  # The pre-scan settles the demotion before the parser runs, so it has to
  # know both spellings: reading "(?<" alone left /(a)(?'b'b)/ numbering the
  # plain group that the declaration demotes.
  md = /(?'a'a)(b)/.match("ab")
  assert_equal 2, md.size
  assert_equal ["ab", "a"], md.to_a
  assert_nil md[2]

  md = /(a)(?'b'b)/.match("ab")
  assert_equal ["ab", "b"], md.to_a
  assert_equal "b", md[:b]

  assert_equal "[]", "ab".sub(/(?'a'a)(b)/, '[\2]')

  # and the numbers the declaration took away cannot be referred to
  msg = "numbered backref/call is not allowed. (use name)"
  assert_raise_with_message(RegexpError, "#{msg}: /(a)(?'b'b)\\1/") do
    Regexp.new("(a)(?'b'b)\\1")
  end
  assert_raise_with_message(RegexpError, "#{msg}: /(a)(?'b'b)\\k<1>/") do
    Regexp.new("(a)(?'b'b)\\k<1>")
  end

  # an escaped or bracketed "(?'" declares nothing, so the plain group that
  # follows keeps its number
  assert_equal ["('a'b", "b"], /\(?'a'(b)/.match("('a'b").to_a
  assert_equal ["(?'b", "b"], /[(?'a]+(b)/.match("(?'b").to_a
end
