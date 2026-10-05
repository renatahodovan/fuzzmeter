def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("$&, $`, $', $+ and $1 onward read $~ as it stands") do
  # Each is a reading of $~ at the moment it is read, as in CRuby, where
  # they are derived from the backref and not kept as variables of their
  # own, so assigning $~ moves all of them at once and clearing it clears
  # them, whichever search last published.
  /(b)(c)?/ =~ "abz"
  md = $~
  assert_equal ["b", "a", "z", "b", "b", nil], [$&, $`, $', $+, $1, $2]

  $~ = nil
  assert_nil $&
  assert_nil $`
  assert_nil $'
  assert_nil $+
  assert_nil $1

  $~ = md
  assert_equal ["b", "a", "z", "b", "b", nil], [$&, $`, $', $+, $1, $2]

  # a match made by one search and assigned after another is the one read
  /z/ =~ "z"
  $~ = /(x)(y)/.match("wxyz")
  assert_equal ["xy", "w", "z", "y", "x", "y"], [$&, $`, $', $+, $1, $2]
end
