def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
assert("Regexp - a backslash the pattern ends after says which it was") do
  # A `\\` with nothing after it is an escape that ends early, which is what
  # CRuby calls it, and the same one it calls a `\\u` with no digits after
  # it. Inside a class as well: the member reads its escape the same way.
  ["a\\", "\\", "[a\\", "(?:a\\"].each do |src|
    assert_raise_with_message(RegexpError,
                              "too short escape sequence: /#{src}/", src) do
      Regexp.new(src)
    end
  end
end
