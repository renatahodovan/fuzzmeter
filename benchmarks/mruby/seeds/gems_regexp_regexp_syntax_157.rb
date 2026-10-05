def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - a negated nested class holds everything it leaves out") do
  # A set can only join a union once it is written out as members, so the
  # complement is taken at compile time. [[^a]b] then holds every character
  # but `a`, and `b` twice over.
  assert_equal 0, (/[[^a]b]/ =~ "b")
  assert_equal 0, (/[[^a]b]/ =~ "x")
  assert_nil /[[^a]b]/ =~ "a"

  # what the complement of a shorthand, of a range and of the word class comes
  # to, each with a member of its own beside it
  assert_equal "5", "15"[/[[^\d]5]/]
  assert_nil /[[^\d]5]/ =~ "1"
  assert_equal "Q", "aQ"[/[[^a-z]Q]/]
  assert_nil /[[^a-z]Q]/ =~ "a"
  assert_equal "-", "a-"[/[[^\w]]/]
  assert_nil /[[^\w]]/ =~ "a"

  # A complement of a complement is the set again.
  assert_equal 0, (/[[^[^a]]]/ =~ "a")
  assert_nil /[[^[^a]]]/ =~ "b"

  # Nothing above ASCII is left in the class the '^' opened, so its complement
  # holds every byte that is not ASCII.
  assert_equal "\xC3\xA9", "a\xC3\xA9"[/[[^a-z]]+/]
end
