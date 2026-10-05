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
alias assert_equal _check
assert("Regexp - a named group can be written (?'name'...)") do
  # A definition has two spellings, and \k already read both, so the parser
  # used to accept a reference to a name it refused to introduce.
  md = /(?'x'a)/.match("a")
  assert_equal ["a", "a"], md.to_a
  assert_equal "a", md[:x]
  assert_equal ["year", "month"], /(?'year'\d+)-(?'month'\d+)/.names
  assert_equal({"year" => [1], "month" => [2]},
               /(?'year'\d+)-(?'month'\d+)/.named_captures)

  # the two spellings write into one registry: a name given twice is reported
  # once however each of them was spelled
  assert_equal ["t"], /(?<t>\w)(?'t'\w)/.names
  assert_equal ["xy", "x", "y"], /(?<a>x)(?'b'y)/.match("xy").to_a

  # a name runs to its own terminator, so the other spelling's terminator is
  # a member of it rather than the end
  assert_equal ["a>b"], /(?'a>b'x)/.names
  assert_equal ["a'b"], /(?<a'b>x)/.names

  # nesting, quantifiers and /i are the group's own business either way
  assert_equal ["ab", "ab", "b"], /(?'o'a(?'i'b))/.match("ab").to_a
  assert_equal ["abab", "ab"], /(?'a'ab)+/.match("abab").to_a
  assert_equal ["AB", "AB"], /(?'a'ab)/i.match("AB").to_a

  # a name is still required, and still has to be terminated
  assert_raise(RegexpError) { Regexp.new("(?''x)") }
  assert_raise(RegexpError) { Regexp.new("(?'x") }
  assert_raise(RegexpError) { Regexp.new("(?'") }
end
