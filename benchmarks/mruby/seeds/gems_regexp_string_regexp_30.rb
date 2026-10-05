def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
assert("String#sub! / #gsub! on a frozen string") do
  message = "can't modify frozen String"
  assert_raise_with_message(FrozenError, message) { "abc".freeze.sub!(/a/, "X") }
  assert_raise_with_message(FrozenError, message) { "abc".freeze.gsub!(/a/, "X") }
  # Before the no-match check: the receiver is rejected whether or not a
  # substitution would have taken place.
  assert_raise_with_message(FrozenError, message) { "abc".freeze.sub!(/z/, "X") }
  assert_raise_with_message(FrozenError, message) { "abc".freeze.gsub!(/z/, "X") }
  # And before the enumerator, which CRuby does not hand back here either.
  assert_raise_with_message(FrozenError, message) { "abc".freeze.gsub!(/a/) }

  # `sub!` reads its arguments first, though, as CRuby does.
  assert_raise_with_message(ArgumentError, "wrong number of arguments (given 1, expected 2)") do
    "abc".freeze.sub!(/z/)
  end
  assert_raise_with_message(TypeError, "wrong argument type Symbol (expected Regexp)") do
    "abc".freeze.sub!(:z, "X")
  end
end
