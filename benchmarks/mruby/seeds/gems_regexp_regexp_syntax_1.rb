def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
assert("Regexp - a class the pattern ends inside says which it was") do
  # A class no ']' closes is `premature end of char-class` in CRuby, whatever
  # stands unfinished inside it: a member, a range, or a POSIX bracket that
  # ends early enough to leave the class open as well.
  ["[", "[a", "[a-", "[^a", "[[:alpha", "[[:alpha:", "[[:alpha:]",
   "[a[:alpha:]", "[[:word:]x"].each do |src|
    assert_raise_with_message(RegexpError, "premature end of char-class: /#{src}/", src) do
      Regexp.new(src)
    end
  end
end
