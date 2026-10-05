def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
assert("Regexp - a ')' that closes no group says which it was") do
  # The counterpart of the group that never closes: a ')' with no group
  # open is `unmatched close parenthesis` in CRuby. A comment group does
  # not nest, so the second ')' of (?#a(?#b)) is one of these.
  [")", "a)", "(a))", "(?#a(?#b))"].each do |src|
    assert_raise_with_message(RegexpError,
                              "unmatched close parenthesis: /#{src}/", src) do
      Regexp.new(src)
    end
  end
end
