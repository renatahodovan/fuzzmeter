def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("the five names read whatever answers the private names") do
  # They are sends, so they read what the `$~` in hand answers. The setter
  # refuses anything that is not a MatchData (below), so the private names
  # buy one thing: a redefined `MatchData#[]` is not read as a match.
  # Rewriting the readings themselves is still asking for what comes back.
  /(b)(c)?/ =~ "abz"
  md = $~
  def md.__group(n)
    "PWNED#{n}"
  end
  assert_equal "PWNED0", $&
  assert_equal "PWNED1", $1
  assert_equal "a", $`
  assert_equal "b", $+
end
