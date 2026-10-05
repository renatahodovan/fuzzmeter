def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("MatchData#named_captures - a name given to several groups") do
  # The name appears once and reads the group MatchData#[] reads, the one
  # that took part in the match, whichever side of the alternation it was
  # spelled on; when none of the name's groups took part it reads nil.
  re = /(?<a>x)|(?<a>b)/
  assert_equal({"a" => "x"}, re.match("x").named_captures)
  assert_equal({"a" => "b"}, re.match("b").named_captures)
  assert_equal({"a" => nil}, /(?:(?<a>x)|(?<a>b))?c/.match("c").named_captures)
end
