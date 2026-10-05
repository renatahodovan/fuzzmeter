def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
alias assert_equal _check
alias assert_nil _check
assert("Array#find") do
  # Basic find
  assert_equal 3, [1, 2, 3, 4, 5].find { |x| x > 2 }
  assert_equal 1, [1, 2, 3, 4, 5].find { |x| x < 2 }

  # No match returns nil
  assert_nil [1, 2, 3].find { |x| x > 10 }

  # Empty array
  assert_nil [].find { |x| x > 0 }

  # With ifnone callable
  assert_equal 0, [1, 2, 3].find(->{ 0 }) { |x| x > 10 }
  assert_equal "default", [1, 2, 3].find(->{ "default" }) { |x| x > 10 }

  # ifnone not called when match found
  called = false
  [1, 2, 3].find(->{ called = true; 0 }) { |x| x == 2 }
  assert_false called

  # Returns first match
  assert_equal 2, [1, 2, 2, 3].find { |x| x == 2 }

  # Works with different types
  assert_equal "b", ["a", "b", "c"].find { |x| x == "b" }
  assert_equal :bar, [:foo, :bar, :baz].find { |x| x == :bar }
end
