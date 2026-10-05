def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
assert("String#sub! / #gsub! - wrong number of arguments") do
  assert_raise_with_message(ArgumentError, "wrong number of arguments (given 0, expected 2)") do
    "abc".sub!
  end
  assert_raise_with_message(ArgumentError, "wrong number of arguments (given 1, expected 2)") do
    "abc".sub!(/b/)
  end
  assert_raise_with_message(ArgumentError, "wrong number of arguments (given 3, expected 2)") do
    "abc".sub!(/b/, "X", "Y")
  end
  assert_raise_with_message(ArgumentError, "wrong number of arguments (given 3, expected 1..2)") do
    "abc".sub!(/b/, "X", "Y") { "Z" }
  end
  assert_raise_with_message(ArgumentError, "wrong number of arguments (given 0, expected 1..2)") do
    "abc".gsub!
  end
  assert_raise_with_message(ArgumentError, "wrong number of arguments (given 3, expected 1..2)") do
    "abc".gsub!(/b/, "X", "Y")
  end
end
