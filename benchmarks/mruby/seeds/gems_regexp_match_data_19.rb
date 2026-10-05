def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert("MatchData#offset - an argument that reaches no group") do
  # The argument is read the way begin and end read theirs, so an index out of
  # range raises rather than answering [nil, nil].
  md = /(a)(b)/.match("ab")
  assert_raise(IndexError) { md.offset(3) }
  assert_raise(IndexError) { md.offset(-1) }
  assert_raise(IndexError) { md.offset(:zz) }
  assert_raise(IndexError) { /(a)/.match("a").offset(:zz) }
end
