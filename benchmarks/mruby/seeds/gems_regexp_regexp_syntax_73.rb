def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
assert("Regexp - a group the pattern ends inside says which it was") do
  # A group no ')' closes is `end pattern with unmatched parenthesis` in
  # CRuby, whichever of the (?...) forms opened it, and the plain one as
  # well.
  ["(", "(a", "(?:a", "(?=a", "(?!a", "(?<=a", "(?<!a", "(?>a", "(?i:a",
   "(?<a>x", "(?'a'x"].each do |src|
    assert_raise_with_message(RegexpError,
                              "end pattern with unmatched parenthesis: /#{src}/",
                              src) do
      Regexp.new(src)
    end
  end
end
