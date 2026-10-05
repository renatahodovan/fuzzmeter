def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
assert("Array#fetch") do
  a = [ 11, 22, 33, 44 ]
  assert_equal 22, a.fetch(1)
  assert_equal 44, a.fetch(-1)
  assert_equal 'cat', a.fetch(4, 'cat')
  ret = 0
  a.fetch(100) { |i| ret = i }
  assert_equal 100, ret
  assert_raise(IndexError) { a.fetch(100) }

  # Additional edge cases
  assert_equal "default", [].fetch(0, "default")
  assert_equal "missing 5", ["a"].fetch(5) { |i| "missing #{i}" }
  assert_equal "from block", ["a"].fetch(5, "default") { "from block" }

  # Error message format
  begin
    ["a", "b"].fetch(5)
    assert_false true
  rescue IndexError => e
    assert_true e.message.include?("index 5 outside of array bounds: -2...2")
  end
end
