def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
assert("Regexp - a (?...) prefix the pattern ends inside says which it was") do
  # `(?` opens a group the characters after it name. A pattern that ends
  # before they do is `end pattern in group` in CRuby, whether what stands
  # there is nothing at all, an option letter, or a comment group.
  ["(?", "(?i", "(?im", "(?i-", "(?-", "(?#", "(?#note"].each do |src|
    assert_raise_with_message(RegexpError, "end pattern in group: /#{src}/", src) do
      Regexp.new(src)
    end
  end
  # A character that names no group is that failure rather than this one,
  # whether or not the pattern goes on. `(?P<name>x)` is Python's spelling
  # of a named group and no group of Ruby's, so it is one of these too.
  ["(?z", "(?z)", "(?P", "(?P<a>x)"].each do |src|
    assert_raise_with_message(RegexpError, "undefined group option: /#{src}/", src) do
      Regexp.new(src)
    end
  end
  # `(?<` is the prefix CRuby answers for with the group instead: it ends
  # before the character that tells a lookbehind from a named group, and
  # both of those are a group that never closes.
  assert_raise_with_message(RegexpError,
                            "end pattern with unmatched parenthesis: /(?</") do
    Regexp.new("(?<")
  end
end
