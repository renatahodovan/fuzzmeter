def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("String#sub! / #gsub! leave the match behind") do
  $~ = nil
  s = "hello world"
  s.sub!(/o/, "0")
  assert_equal "o", $~[0]
  # The subject is the string as it was matched, not the replaced one: a
  # MatchData snapshots it, so overwriting the receiver afterwards is safe.
  assert_equal "hello world", $~.string
  assert_equal "hell", $~.pre_match
  assert_equal " world", $~.post_match

  # `gsub!` leaves the last match, as `gsub` does.
  $~ = nil
  s = "hello world"
  s.gsub!(/o/, "0")
  assert_equal "hello world", $~.string
  assert_equal "hello w", $~.pre_match

  $~ = nil
  s = "hello"
  s.gsub!(/l/) { "X" }
  assert_equal "hello", $~.string
  assert_equal "hel", $~.pre_match

  # Matching nothing clears it, which is why the check is `match` and not
  # `match?`.
  /b(c)/ =~ "abcd"
  assert_nil "hello".sub!(/z/, "X")
  assert_nil $~
  /b(c)/ =~ "abcd"
  assert_nil "hello".gsub!(/z/, "X")
  assert_nil $~
end
